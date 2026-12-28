import 'package:school_app_flutter/features/classes/data/datasources/offline/composed_classroom_sql.dart';
import 'package:school_app_flutter/core/helpers/person_name_comparator.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/database/projections/enrollment_suspension_sql.dart';
import 'package:school_app_flutter/core/offline/db_batching.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_dto.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_sql.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_member_dto.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_transfer_ack.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_transfer_pull_models.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_transfer_row.dart';

/// Accès sqflite aux tables du module Classe (`ref_classrooms`,
/// `ref_classroom_members` + événement `classroom_transfers`). Upsert du delta
/// de pull (CF2), lectures offline **composées** (CF3/CF4 : miroir ± transferts
/// pending), écriture-événement de transfert et application de l'ACK.
class ClassroomLocalDataSource {
  final Database _db;

  const ClassroomLocalDataSource(this._db);

  static const String classroomsTable = 'ref_classrooms';
  static const String membersTable = 'ref_classroom_members';
  static const String transfersTable = 'classroom_transfers';

  /// Classe courante COMPOSÉE d'un élève : le dernier transfert local **non
  /// synchronisé** gagne, sinon le miroir. Sous-requête corrélée (année portée
  /// par la ligne membre `m`), réutilisée par le roster et son flag pending.
  static final String _composedClassroomExpr = composedClassroomSql('m');

  /// `1` si l'élève a un transfert local non synchronisé (⇒ il est dans la
  /// classe consultée VIA ce transfert : la pastille pending s'affiche).
  static const String _hasPendingExpr =
      '''
    EXISTS(
      SELECT 1 FROM $transfersTable t
       WHERE t.student_id = m.student_id
         AND t.academic_year_id = m.academic_year_id
         AND t.sync_status <> 'SYNCED'
    ) AS has_pending_transfer''';

  /// Upsert transactionnel (par lots) d'une page de classes pullées (CF2, flux
  /// `classrooms` — indépendant du roster). `synced_at` posé sur chaque ligne
  /// touchée (fraîcheur ADR-002). `REPLACE` sur la PK = idempotent.
  Future<void> upsertClassrooms({
    required List<ClassroomDto> classrooms,
    required int syncedAt,
  }) async {
    await applyInBatches(
      _db,
      classrooms,
      apply: (txn, chunk) async {
        final batch = txn.batch();
        for (final c in chunk) {
          batch.insert(
            classroomsTable,
            c.toMap(syncedAt: syncedAt),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        await batch.commit(noResult: true);
      },
    );
  }

  /// Upsert transactionnel (par lots) d'une page de membres pullés (CF2, flux
  /// `classroom-members` — indépendant des classes). `synced_at` posé sur
  /// chaque ligne touchée (fraîcheur ADR-002). `REPLACE` sur la PK = idempotent.
  /// Le statut tiré cède à la désactivation locale de l'élève, s'il en a une.
  Future<void> upsertMembers({
    required List<ClassroomMemberDto> members,
    required int syncedAt,
  }) async {
    await applyInBatches(
      _db,
      members,
      apply: (txn, chunk) async {
        // Un mouvement de ce poste qui attend encore a pu poser une ligne
        // provisoire, ou retirer un élève : la page ne l'écrase pas.
        if (await ClassroomMovementSql.hasPending(txn)) {
          for (final m in chunk) {
            await ClassroomMovementSql.putMember(
              txn,
              m.toMap(syncedAt: syncedAt),
            );
          }
        } else {
          final batch = txn.batch();
          for (final m in chunk) {
            batch.insert(
              membersTable,
              m.toMap(syncedAt: syncedAt),
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
          await batch.commit(noResult: true);
        }
        // Le `REPLACE` vient d'écraser le statut : une désactivation posée
        // hors ligne et pas encore envoyée le reprend.
        await EnrollmentSuspensionSql.reapplyAfterMemberPull(
          txn,
          chunk.map((m) => m.studentId),
        );
      },
    );
  }

  /// Classes d'une année (et niveau optionnel), triées par nom. Lecture directe
  /// des compteurs pré-agrégés — **sans charger le roster** (CF3).
  Future<List<ClassroomDto>> getClassrooms({
    required String academicYearId,
    String? schoolLevelId,
  }) async {
    final where = StringBuffer('academic_year_id = ?');
    final args = <Object?>[academicYearId];
    if (schoolLevelId != null) {
      where.write(' AND school_level_id = ?');
      args.add(schoolLevelId);
    }
    final rows = await _db.query(
      classroomsTable,
      where: where.toString(),
      whereArgs: args,
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(ClassroomDto.fromMap).toList(growable: false);
  }

  /// Une classe par id (`null` si absente localement).
  Future<ClassroomDto?> getClassroomById(String classroomId) async {
    final rows = await _db.query(
      classroomsTable,
      where: 'id = ?',
      whereArgs: [classroomId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ClassroomDto.fromMap(rows.first);
  }

  /// Roster ACTIVE **composé** d'une classe (CF3/CF4) : les élèves dont la classe
  /// courante (miroir ± transferts pending) vaut [classroomId]. Retire ceux
  /// partis (transfert pending sortant), ajoute ceux venus (transfert pending
  /// entrant, marqués `hasPendingTransfer`). Zéro jointure sur le snapshot.
  Future<List<ClassroomMemberDto>> getRoster(String classroomId) async {
    final rows = await _db.rawQuery(
      'SELECT m.*, $_hasPendingExpr '
      'FROM $membersTable m '
      "WHERE m.status = 'ACTIVE' AND $_composedClassroomExpr = ?",
      [classroomId],
    );
    return _inOrder(rows);
  }

  /// L'ordre des trois onglets et des documents : SQLite ne sait pas replier
  /// les accents, « ÉMILE » passerait après « ZOLA ».
  static List<ClassroomMemberDto> _inOrder(List<Map<String, Object?>> rows) =>
      rows.map(ClassroomMemberDto.fromMap).toList()..sort(
        PersonNameComparator.by(
          lastName: (m) => m.studentLastName,
          surname: (m) => m.studentMiddleName,
          firstName: (m) => m.studentFirstName,
          id: (m) => m.studentId,
        ),
      );

  /// Recherche locale dans le roster ACTIVE composé (CF3) : filtre nom /
  /// post-nom / prénom, insensible à la casse — reproduit `members/search` sans
  /// réseau, sur la composition (transferts pending inclus).
  Future<List<ClassroomMemberDto>> searchRoster({
    required String classroomId,
    required String query,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return getRoster(classroomId);
    final like = '%${trimmed.toLowerCase()}%';
    final rows = await _db.rawQuery(
      'SELECT m.*, $_hasPendingExpr '
      'FROM $membersTable m '
      "WHERE m.status = 'ACTIVE' AND $_composedClassroomExpr = ? AND ("
      'LOWER(m.student_first_name) LIKE ? OR '
      'LOWER(m.student_last_name) LIKE ? OR '
      'LOWER(m.student_middle_name) LIKE ?)',
      [classroomId, like, like, like],
    );
    return _inOrder(rows);
  }

  /// Écrit l'événement de transfert **et** enfile l'outbox dans **une**
  /// transaction (régime A, patron `finance_payment_write_dao`). **Aucun UPDATE
  /// du miroir `ref_classroom_members`** : la classe courante se compose à la
  /// lecture. `REPLACE` sur la PK = idempotent (rejeu d'écriture sûr).
  Future<void> recordTransferWithOutbox({
    required ClassroomTransferRow row,
    required OutboxEntry outboxEntry,
  }) async {
    await _db.transaction((txn) async {
      await txn.insert(
        transfersTable,
        row.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await OutboxDao(txn).enqueue(outboxEntry);
    });
  }

  /// Transferts **SYNCED** d'un élève sur l'année, triés par `transferred_at`
  /// croissant (F6) : bornes des intervalles d'appartenance du dénominateur
  /// d'assiduité. SYNCED seulement — le calcul par intervalles n'est fiable
  /// qu'une fois l'historique consolidé (bootstrapComplete des transferts).
  Future<List<ClassroomTransferRow>> getStudentSyncedTransfers({
    required String studentId,
    required String academicYearId,
  }) async {
    final rows = await _db.query(
      transfersTable,
      where: 'student_id = ? AND academic_year_id = ? AND sync_status = ?',
      whereArgs: [studentId, academicYearId, SyncState.synced.dbValue],
      orderBy: 'transferred_at ASC',
    );
    return rows.map(ClassroomTransferRow.fromMap).toList(growable: false);
  }

  /// Applique un lot de transferts **pullés** (CF4/F5) — SYNCED, idempotents
  /// (`REPLACE` sur la PK). Le `school_level_id` (absent du contrat) est résolu
  /// depuis `ref_classrooms(to)` (`''` si la classe n'est pas encore en base :
  /// champ non lu pour un SYNCED). Renvoie le nombre de lignes appliquées.
  ///
  /// ⚠ N'écrit **que** `classroom_transfers` — jamais le miroir : l'appartenance
  /// arrive par le pull de `ref_classroom_members`. Un transfert SYNCED ne
  /// compose pas (sa vérité est déjà dans le miroir) ; il sert les intervalles
  /// d'assiduité (F6).
  Future<int> applyPulledTransfers(
    List<ClassroomTransferDeltaDto> deltas,
    int syncedAt,
  ) async {
    if (deltas.isEmpty) return 0;
    var applied = 0;
    await _db.transaction((txn) async {
      for (final d in deltas) {
        final level = await txn.query(
          classroomsTable,
          columns: ['school_level_id'],
          where: 'id = ?',
          whereArgs: [d.toClassroomId],
          limit: 1,
        );
        final schoolLevelId = level.isEmpty
            ? ''
            : (level.first['school_level_id'] as String?) ?? '';
        await txn.insert(
          transfersTable,
          d.toRow(syncedAt: syncedAt, schoolLevelId: schoolLevelId).toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        applied++;
      }
    });
    return applied;
  }

  /// Applique l'ACK serveur (CF4 §4.3) en **une** transaction : repositionne le
  /// miroir (appartenance canonique), remplace les compteurs des DEUX classes,
  /// puis scelle le transfert SYNCED — passage de témoin atomique.
  ///
  /// SYNCED **seulement si** le miroir a bien été repositionné (la membership a
  /// touché une ligne). Sinon on laisse pending : la composition à la lecture
  /// continue d'afficher l'élève dans la destination (sens de panne
  /// conservateur), la vérité arrivera au prochain pull du roster.
  Future<void> applyTransferAck(
    ClassroomTransferAck ack, {
    required int nowMs,
  }) async {
    await _db.transaction((txn) async {
      // `membership` absente (rejeu d'un transfert dont l'appartenance serveur
      // n'existe plus) : rien à repositionner. On retombe sur le même sens de
      // panne conservateur qu'un update à 0 ligne — le transfert reste pending,
      // la vérité viendra du prochain pull du roster.
      final m = ack.membership;
      final updated = m == null
          ? 0
          : await txn.update(
              membersTable,
              {
                'classroom_id': m.classroomId,
                if (m.status != null) 'status': m.status,
                'synced_at': nowMs,
              },
              where: 'student_id = ? AND academic_year_id = ?',
              whereArgs: [m.studentId, m.academicYearId],
            );

      // Compteurs recalculés, autoritaires (ADR-002) — on remplace le miroir,
      // on ne dérive jamais un compteur local.
      for (final c in ack.classrooms) {
        await txn.update(
          classroomsTable,
          {
            'total_count': c.totalCount,
            'female_count': c.femaleCount,
            'male_count': c.maleCount,
            if (c.capacity != null) 'capacity': c.capacity,
            'synced_at': nowMs,
          },
          where: 'id = ?',
          whereArgs: [c.id],
        );
      }

      if (updated == 0) return; // miroir non repositionné → on garde pending
      await txn.update(
        transfersTable,
        {
          'sync_status': SyncState.synced.dbValue,
          'server_updated_at': ack.serverUpdatedAt,
          'synced_at': nowMs,
        },
        where: 'id = ?',
        whereArgs: [ack.transferId],
      );
    });
  }

  /// Retire un transfert que le serveur a refusé : resté non synchronisé, il
  /// masquerait la vraie classe à chaque lecture.
  Future<void> discardRefusedTransfer(String transferId) => _db.delete(
    transfersTable,
    where: 'id = ? AND sync_status <> ?',
    whereArgs: [transferId, SyncState.synced.dbValue],
  );

  /// Parmi [studentIds], ceux que l'effectif de [classroomId] ne porte pas,
  /// actifs ou non : le serveur refuserait l'appel entier pour un seul. Vide si
  /// l'effectif n'est pas sur la tablette — rien ne permet alors de juger.
  Future<Set<String>> studentsOutsideClassroom({
    required String classroomId,
    required String academicYearId,
    required List<String> studentIds,
  }) async {
    final rows = await _db.query(
      membersTable,
      columns: ['student_id'],
      where: 'classroom_id = ? AND academic_year_id = ?',
      whereArgs: [classroomId, academicYearId],
    );
    if (rows.isEmpty) return const {};
    final inside = {for (final r in rows) r['student_id']! as String};
    return studentIds.toSet().difference(inside);
  }

  /// Classe courante **composée** d'un élève (CF3/CF4, cf. [_composedClassroomExpr])
  /// pour une année : un transfert local non synchronisé gagne, sinon le
  /// miroir. `null` si l'élève n'a pas (encore) de ligne membre locale pour
  /// cette année (ex. roster pas encore pullé).
  ///
  /// ⚠️ **Seuls les rattachements `ACTIVE` répondent.** `INACTIVE` n'est pas une
  /// anomalie : côté serveur il signifie « cet élève a QUITTÉ cette classe »,
  /// conservé comme historique (sortie, transfert) et descendu **exprès** par la
  /// synchro, qui propage les deux valeurs. Sans ce filtre, un élève transféré
  /// se résolvait vers la classe qu'il venait de quitter — et c'est l'appel des
  /// présences qui s'y faisait.
  ///
  /// ⚠️ **Une seule ligne par `(student_id, academic_year_id)` n'est PAS une
  /// hypothèse sûre, et ce commentaire disait le contraire.** Il annonçait un
  /// filet « si cette hypothèse était un jour violée » : elle l'est **par
  /// conception serveur**. La clé primaire est `id`, l'upsert remplace sur `id`,
  /// et un déplacement A→B laisse donc DEUX lignes pour la même année — une
  /// `INACTIVE` en A, une `ACTIVE` en B.
  ///
  /// C'est ce commentaire qui a fait croire le cas impossible, et le tri qu'il
  /// décrivait ne départageait rien : les deux lignes sont écrites dans la même
  /// transaction serveur, donc **`updated_at` est le plus souvent égal** — et il
  /// est nullable, si bien que deux valeurs nulles font retomber le départage
  /// sur l'ordre physique. Le tri répond d'ailleurs à « quelle ligne a changé en
  /// dernier », jamais à « laquelle est active ».
  ///
  /// Un élève **désactivé** n'a plus de ligne `ACTIVE` : son appartenance
  /// courante répond alors, pour que ses statistiques passées restent justes.
  ///
  /// Le filtre rend donc le cas nominal univoque. **Le tri reste** : rien en SQL
  /// n'impose l'unicité, et un filet dont on a mesuré la faiblesse vaut mieux
  /// que pas de filet.
  Future<String?> getCurrentClassroomId({
    required String studentId,
    required String academicYearId,
  }) async {
    final rows = await _db.rawQuery(
      'SELECT $_composedClassroomExpr AS classroom_id '
      'FROM $membersTable m '
      'WHERE m.student_id = ? AND m.academic_year_id = ? '
      'AND ${EnrollmentSuspensionSql.activeOrSuspendedCurrent('m')} '
      "ORDER BY (m.status = 'ACTIVE') DESC, m.updated_at DESC LIMIT 1",
      [studentId, academicYearId],
    );
    if (rows.isEmpty) return null;
    return rows.first['classroom_id'] as String?;
  }

  /// Parmi [studentIds], ceux dont un transfert ou un placement local n'est
  /// **pas encore synchronisé** pour [academicYearId].
  ///
  /// Sert la garde de push CLASSE → PRÉSENCE. Le roster que lit l'appel est
  /// COMPOSÉ (cf. [_composedClassroomExpr]) : un élève déjà déplacé en local
  /// figure dans sa NOUVELLE classe alors que le serveur l'ignore encore. Son
  /// absence part alors dans un agrégat que `requireAllInRoster` rejette en 422
  /// — et un 422 est terminal, donc c'est la journée ENTIÈRE de la classe qui
  /// est perdue pour un seul élève.
  ///
  /// Découpé en lots : SQLite plafonne le nombre de variables liées d'une
  /// requête (999 par défaut), et un `IN (…)` sur un gros roster le dépasserait.
  Future<Set<String>> studentsWithPendingTransfer({
    required List<String> studentIds,
    required String academicYearId,
  }) async {
    if (studentIds.isEmpty) return const <String>{};

    final pending = <String>{};
    for (var start = 0; start < studentIds.length; start += _inClauseChunk) {
      final end = start + _inClauseChunk < studentIds.length
          ? start + _inClauseChunk
          : studentIds.length;
      final chunk = studentIds.sublist(start, end);
      final rows = await _db.rawQuery(
        'SELECT DISTINCT student_id FROM $transfersTable '
        'WHERE academic_year_id = ? AND sync_status <> ? '
        'AND student_id IN (${List.filled(chunk.length, '?').join(',')})',
        [academicYearId, SyncState.synced.dbValue, ...chunk],
      );
      pending
        ..addAll(rows.map((r) => r['student_id'] as String))
        ..addAll(
          await ClassroomMovementSql.studentsAwaiting(
            _db,
            academicYearId,
            chunk,
          ),
        );
    }
    return pending;
  }

  /// Taille de lot d'un `IN (…)` — sous le plafond de variables liées de SQLite.
  static const int _inClauseChunk = 500;

  /// Nombre d'élèves ACTIVE d'une classe (effectif pour le taux dérivé AF-3).
  Future<int> countActiveRoster(String classroomId) async {
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) AS c FROM $membersTable '
      'WHERE classroom_id = ? AND status = ?',
      [classroomId, 'ACTIVE'],
    );
    return (rows.first['c'] as int?) ?? 0;
  }
}
