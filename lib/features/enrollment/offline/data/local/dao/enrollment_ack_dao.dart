import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/review_note.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_dao_support.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_models.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/provisional_charge_dissolver.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Réconciliation locale à partir de la réponse serveur (contrat
/// `EnrollmentAggregateResponse`) : remap canonique au succès (201/200) et
/// bascule SYNC_ERROR au rejet de validation (422).
class EnrollmentAckDao {
  final Database _db;

  const EnrollmentAckDao(this._db);

  /// Applique la réponse canonique du commit (201/200) dans une transaction :
  /// matricule, parent provisoire→canonique dans `parents` ET
  /// `student_parent`, document PROV→DEFINITIVE, sync_status=SYNCED.
  /// [enrollmentId] = id client poussé (corrélation ; absent du corps de réponse).
  ///
  /// [entryId] / [entryCreatedAt] : l'entrée d'outbox qui vient de partir.
  /// Si un enregistrement plus récent l'a remplacée pendant l'envoi (même id,
  /// autre `created_at`, Dossier v2), le dossier **reste** `PENDING_SYNC` :
  /// la saisie qu'il porte n'est pas encore au serveur. Le reste de l'accusé
  /// (matricule, remap des tuteurs, créances) s'applique.
  Future<void> applyEnrollmentAck(
    EnrollmentAggregateResponse response, {
    required String enrollmentId,
    required int nowMs,
    String? entryId,
    int? entryCreatedAt,
  }) async {
    await _db.transaction((txn) async {
      final superseded = await supersededIn(txn, entryId, entryCreatedAt);
      // Élève : matricule + SYNCED.
      await _studentAck(txn, enrollmentId, response, nowMs, superseded);

      // Parents : remap provisoire → canonique dans parents ET student_parent.
      await _parentAck(response, txn, nowMs);

      // Document : PROV-… → DEFINITIVE (numéro scellé serveur).
      await _documentAck(response, txn, enrollmentId);

      // Inscription : SYNCED (+ code / statut serveur).
      await _enrollmentAck(txn, nowMs, response, enrollmentId, superseded);

      // Réductions réellement gravées (ADR-021 V1).
      await _reductionAck(txn, nowMs, response, enrollmentId);

      // Créances autoritaires : elles remplacent les provisoires du semis.
      await _chargesAck(txn, response, nowMs);

      // R13 : numéros refusés car déjà à un autre parent.
      await _parentConflictsAck(txn, response, enrollmentId);
    });
  }

  /// Le serveur a accepté le dossier sans poser un numéro qui appartient
  /// déjà à un autre parent (contrat v2, défaut de Q2). Le poste fait de même
  /// en local — sinon le numéro resterait affiché sur le mauvais tuteur — et
  /// pose sur le dossier une note « à vérifier », lisible par l'écran
  /// ([ReviewNote]). Retirer le principal fait monter le premier secondaire.
  Future<void> _parentConflictsAck(
    Transaction txn,
    EnrollmentAggregateResponse response,
    String enrollmentId,
  ) async {
    if (response.parentConflicts.isEmpty) {
      // Un accusé sans conflit lève la note d'un envoi précédent : le dossier
      // a été corrigé et repoussé.
      await txn.update(
        'enrollments',
        {'review_note': null},
        where: 'id = ? AND review_note IS NOT NULL',
        whereArgs: [enrollmentId],
      );
      return;
    }
    for (final conflict in response.parentConflicts) {
      final parentId = conflict.canonicalParentId ?? conflict.parentClientId;
      if (parentId == null || conflict.phone.isEmpty) continue;
      await removeParentPhone(txn, parentId, conflict.phone);
    }
    await txn.update(
      'enrollments',
      {
        'review_note': ReviewNote.encode([
          for (final c in response.parentConflicts)
            ReviewNoteItem(c.code, phone: c.phone, ownerName: c.ownerName),
        ]),
      },
      where: 'id = ?',
      whereArgs: [enrollmentId],
    );
  }

  /// Le grand-livre local prend l'autorité du serveur, dans la transaction même
  /// de l'accusé.
  ///
  /// Le serveur matérialise les créances DANS la transaction d'inscription : ce
  /// qui revient ici est la vérité, et le poste n'a plus à attendre le pull. Ce
  /// qu'il attendait, entre-temps, c'était d'encaisser sur des créances
  /// provisoires — dont les ids sont locaux et dont le semis, avant qu'il ne
  /// matérialise chaque ligne de grille, ne fabriquait qu'une tranche sur sept.
  ///
  /// Chaque créance dissout d'abord sa jumelle provisoire (par tarif quand les
  /// deux côtés en portent un : la nature ne départage plus deux tranches d'un
  /// même minerval), puis s'écrit en REPLACE. Les imputations déjà posées
  /// suivent l'id canonique — un encaissement fait avant le push n'est ni perdu
  /// ni déplacé de tranche.
  ///
  /// `charges` vide est un cas NORMAL (pré-inscription, ou inscription sans
  /// niveau) : rien à faire, et surtout rien à purger — le serveur n'a pas dit
  /// que l'élève ne doit rien, il a dit qu'il n'avait rien à matérialiser.
  Future<void> _chargesAck(
    Transaction txn,
    EnrollmentAggregateResponse response,
    int nowMs,
  ) async {
    for (final charge in response.charges) {
      await dissolveProvisionalTwins(
        txn,
        studentId: charge.studentId,
        academicYearId: charge.academicYearId,
        feeCode: charge.feeCode,
        // Passé explicitement : la canonique n'est écrite qu'APRÈS, le repli
        // qui la relit en base ne la trouverait donc pas.
        feeTariffId: charge.feeTariffId,
        realChargeId: charge.id,
      );
      await txn.insert(
        'student_charges',
        charge.toLocalModel(nowMs).toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> _documentAck(
    EnrollmentAggregateResponse response,
    Transaction txn,
    String enrollmentId,
  ) async {
    if (response.documents.isNotEmpty) {
      final doc = response.documents.first;
      await txn.update(
        'generated_documents',
        {'number': doc.documentNumber, 'status': 'DEFINITIVE'},
        where: 'enrollment_id = ? AND doc_domain = ?',
        whereArgs: [enrollmentId, 'ENROLLMENT'],
      );
    }
  }

  Future<void> _enrollmentAck(
    Transaction txn,
    int nowMs,
    EnrollmentAggregateResponse response,
    String enrollmentId,
    bool superseded,
  ) async {
    await txn.update(
      'enrollments',
      {
        if (!superseded) ...{
          'sync_status': SyncState.synced.dbValue,
          'sync_error': null,
          // Les sections enregistrées sont au serveur : le journal les dira.
          'dossier_pending_sections': null,
          'dossier_saved_at': null,
        },
        'synced_at': nowMs,
        if (response.enrollment.enrollmentCode != null)
          'enrollment_code': response.enrollment.enrollmentCode,
        if (response.enrollment.status != null)
          'status': response.enrollment.status,
      },
      where: 'id = ?',
      whereArgs: [enrollmentId],
    );
  }

  /// Ce que le serveur a RÉELLEMENT gravé remplace ce qu'on a déclaré.
  ///
  /// Il a pu refuser un code qui avait quitté le barème pendant que la tablette
  /// était hors ligne. Garder la déclaration ferait afficher au guichet une
  /// réduction que personne n'a accordée — et le pull suivant, lui, dirait la
  /// vérité : deux écrans contradictoires à quelques minutes d'intervalle.
  ///
  /// Section absente (`null`) = accusé d'un serveur antérieur au champ : on
  /// garde la déclaration locale, faute de mieux. Elle repartira telle quelle
  /// au prochain push, et le pull la corrigera quand le serveur saura en
  /// parler.
  Future<void> _reductionAck(
    Transaction txn,
    int nowMs,
    EnrollmentAggregateResponse response,
    String enrollmentId,
  ) async {
    final codes = response.reductionCodes;
    if (codes == null) return;

    await txn.delete(
      'enrollment_reductions',
      where: 'enrollment_id = ?',
      whereArgs: [enrollmentId],
    );
    for (final code in codes.toSet()) {
      await txn.insert('enrollment_reductions', {
        'enrollment_id': enrollmentId,
        'reduction_code': code,
        'updated_at': nowMs,
      });
    }
  }

  Future<void> _parentAck(
    EnrollmentAggregateResponse response,
    Transaction txn,
    int nowMs,
  ) async {
    for (final p in response.parents) {
      if (p.providedId == p.canonicalId) {
        await txn.update(
          'parents',
          {'sync_status': SyncState.synced.dbValue, 'synced_at': nowMs},
          where: 'id = ?',
          whereArgs: [p.canonicalId],
        );
        continue;
      }
      final canonicalExists = await txn.query(
        'parents',
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [p.canonicalId],
        limit: 1,
      );
      if (canonicalExists.isNotEmpty) {
        // Le canonique existe déjà (fratrie déjà synchro) : on repointe le
        // lien et on supprime le provisoire.
        await txn.rawUpdate(
          'UPDATE OR REPLACE student_parent SET parent_id = ? '
          'WHERE parent_id = ?',
          [p.canonicalId, p.providedId],
        );
        await txn.delete('parents', where: 'id = ?', whereArgs: [p.providedId]);
      } else {
        await txn.update(
          'parents',
          {
            'id': p.canonicalId,
            'sync_status': SyncState.synced.dbValue,
            'synced_at': nowMs,
          },
          where: 'id = ?',
          whereArgs: [p.providedId],
        );
        await txn.rawUpdate(
          'UPDATE OR REPLACE student_parent SET parent_id = ? '
          'WHERE parent_id = ?',
          [p.canonicalId, p.providedId],
        );
      }
      // Les numéros secondaires suivent le tuteur (v91) : sans cela, ils
      // resteraient sous l'id provisoire et le prochain push n'enverrait plus
      // que le principal. Un numéro déjà connu du canonique est gardé une
      // fois.
      await txn.rawUpdate(
        'UPDATE OR IGNORE parent_secondary_phones SET parent_id = ? '
        'WHERE parent_id = ?',
        [p.canonicalId, p.providedId],
      );
      await txn.delete(
        'parent_secondary_phones',
        where: 'parent_id = ?',
        whereArgs: [p.providedId],
      );
    }
  }

  Future<void> _studentAck(
    Transaction txn,
    String enrollmentId,
    EnrollmentAggregateResponse response,
    int nowMs,
    bool superseded,
  ) async {
    final rows = await txn.query(
      'enrollments',
      columns: ['student_id', 'school_level_id'],
      where: 'id = ?',
      whereArgs: [enrollmentId],
      limit: 1,
    );
    final studentId = rows.isNotEmpty
        ? rows.first['student_id'] as String
        : response.student.id;
    await txn.update(
      'students',
      {
        if (response.student.matriculationNumber != null)
          'matriculation_number': response.student.matriculationNumber,
        // L'e-mail attribué à l'ACK n'est plus recopié (ADR-015 F8, schéma v27) :
        // personne ne le relisait — contrairement au matricule juste au-dessus,
        // qui remonte jusqu'au ticket imprimé. Une colonne restée NULL, c'est
        // exactement l'état voulu.
        if (!superseded) 'sync_status': SyncState.synced.dbValue,
        'synced_at': nowMs,
      },
      where: 'id = ?',
      whereArgs: [studentId],
    );
    if (rows.isEmpty) return;
    final annual = await annualMatriculationIn(
      txn,
      classic: response.student.matriculationNumber,
      schoolLevelId: rows.first['school_level_id'] as String?,
    );
    if (annual == null) return;
    await txn.update(
      'enrollments',
      {'annual_matriculation_number': annual},
      where: 'id = ?',
      whereArgs: [enrollmentId],
    );
  }

  /// Refus `DUPLICATE_STUDENT` d'un dossier saisi hors ligne : le serveur a
  /// reconnu un élève existant. Le dossier passe en erreur et garde, dans sa
  /// note, les élèves reconnus — l'écran propose de le rattacher à l'un
  /// d'eux (rien n'existe au serveur de l'élève refusé).
  ///
  /// [entryId] / [entryCreatedAt] : même garde que [markEnrollmentSyncError]
  /// — un refus de l'ancien envoi ne marque ni ne note un dossier qu'un
  /// enregistrement plus récent, encore en file, a déjà corrigé.
  Future<void> markDuplicateStudent(
    String enrollmentId,
    String message,
    List<ReviewNoteItem> matches, {
    required int nowMs,
    String? entryId,
    int? entryCreatedAt,
  }) => _db.transaction((txn) async {
    if (await supersededIn(txn, entryId, entryCreatedAt)) return;
    await _markSyncErrorIn(txn, enrollmentId, message, nowMs);
    await txn.update(
      'enrollments',
      {'review_note': ReviewNote.encode(matches)},
      where: 'id = ?',
      whereArgs: [enrollmentId],
    );
  });

  /// L'entrée [entryId] poussée à [entryCreatedAt] a-t-elle été remplacée
  /// pendant l'envoi par un enregistrement plus récent, encore en file ?
  /// Sans [entryId] (appelants historiques), jamais.
  static Future<bool> supersededIn(
    DatabaseExecutor txn,
    String? entryId,
    int? entryCreatedAt,
  ) async {
    if (entryId == null || entryCreatedAt == null) return false;
    final rows = await txn.query(
      OutboxDao.table,
      columns: ['created_at'],
      where: 'id = ? AND status = ?',
      whereArgs: [entryId, OutboxStatus.pending.dbValue],
      limit: 1,
    );
    return rows.isNotEmpty && rows.single['created_at'] != entryCreatedAt;
  }

  /// Rejet de validation (HTTP 422) : passe l'inscription et son élève en
  /// SYNC_ERROR (terminal, non rejoué jusqu'à correction + re-push).
  ///
  /// [entryId] / [entryCreatedAt] : même garde que [applyEnrollmentAck] — un
  /// refus de l'ancien envoi ne marque pas un dossier qu'un enregistrement
  /// plus récent, encore en file, a déjà corrigé.
  Future<void> markEnrollmentSyncError(
    String enrollmentId,
    String message, {
    required int nowMs,
    String? entryId,
    int? entryCreatedAt,
  }) => _db.transaction((txn) async {
    if (await supersededIn(txn, entryId, entryCreatedAt)) return;
    await _markSyncErrorIn(txn, enrollmentId, message, nowMs);
  });

  static Future<void> _markSyncErrorIn(
    DatabaseExecutor txn,
    String enrollmentId,
    String message,
    int nowMs,
  ) async {
    await txn.update(
      'enrollments',
      {
        'sync_status': SyncState.syncError.dbValue,
        'sync_error': message,
        'updated_at': nowMs,
      },
      where: 'id = ?',
      whereArgs: [enrollmentId],
    );
    final rows = await txn.query(
      'enrollments',
      columns: ['student_id'],
      where: 'id = ?',
      whereArgs: [enrollmentId],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      await txn.update(
        'students',
        {'sync_status': SyncState.syncError.dbValue},
        where: 'id = ?',
        whereArgs: [rows.first['student_id']],
      );
    }
  }
}
