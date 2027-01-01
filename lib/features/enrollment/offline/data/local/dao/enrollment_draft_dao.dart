import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/guardian_replacement.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_dao_support.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';

/// Écritures **DRAFT incrémentales** du wizard offline-first (M1) : chaque étape
/// persiste un brouillon local ; la finalisation bascule DRAFT → PENDING_SYNC et
/// enfile l'agrégat outbox.
class EnrollmentDraftDao {
  /// Id déterministe de l'entrée d'outbox de l'agrégat d'une inscription :
  /// une seule entrée par inscription, remplacée à chaque confirmation.
  static String aggregateEntryId(String enrollmentId) =>
      'outbox-enr-$enrollmentId';

  final Database _db;

  const EnrollmentDraftDao(this._db);

  static const _identityColumns = [
    'sync_status',
    'first_name',
    'last_name',
    'surname',
    'date_of_birth',
  ];

  static bool _identityChanged(
    Map<String, Object?> row,
    StudentLocalModel next,
  ) =>
      row['sync_status'] == SyncState.draft.dbValue &&
      (row['first_name'] != next.firstName ||
          row['last_name'] != next.lastName ||
          row['surname'] != next.surname ||
          row['date_of_birth'] != next.dateOfBirth);

  /// Écrit la ligne élève de l'étape Identité en état **DRAFT** — sémantique
  /// **préservante** : si la ligne DRAFT existe déjà (ré-entrée sur l'étape, ou
  /// brouillon **seedé** RE/PRE), seules les colonnes d'identité sont mises à
  /// jour — jamais l'adresse ni un matricule déjà posé (le matricule n'est
  /// écrit que s'il est fourni). Sinon, insertion complète.
  Future<void> insertDraftStudent(
    StudentLocalModel student, {
    String? reopenEnrollmentId,
  }) async {
    await _db.transaction((txn) async {
      if (reopenEnrollmentId != null) {
        await reopenFinalizedDossier(
          txn,
          reopenEnrollmentId,
          nowMs: student.updatedAt,
        );
      }
      final existing = await txn.query(
        'students',
        columns: _identityColumns,
        where: 'id = ?',
        whereArgs: [student.id],
        limit: 1,
      );
      if (existing.isEmpty) {
        final map = student.toMap()..['sync_status'] = SyncState.draft.dbValue;
        await txn.insert('students', map);
        return;
      }
      // « Ce n'est pas le même élève » valait pour l'identité vue dans la
      // fenêtre des doublons : une autre identité doit être revue.
      if (_identityChanged(existing.single, student)) {
        await txn.update(
          'enrollments',
          {'confirmed_not_duplicate': 0},
          where: 'student_id = ? AND sync_status = ?',
          whereArgs: [student.id, SyncState.draft.dbValue],
        );
      }
      await txn.update(
        'students',
        {
          'first_name': student.firstName,
          'last_name': student.lastName,
          'surname': student.surname,
          'gender': student.gender,
          'date_of_birth': student.dateOfBirth,
          'birth_place': student.birthPlace,
          'nationality': student.nationality,
          if (student.matriculationNumber != null)
            'matriculation_number': student.matriculationNumber,
          'updated_at': student.updatedAt,
        },
        where: 'id = ? AND sync_status = ?',
        whereArgs: [student.id, SyncState.draft.dbValue],
      );
    });
  }

  /// Écrit la ligne inscription de l'étape Identité en état **DRAFT** — même
  /// sémantique préservante : une ligne DRAFT existante (seed RE/PRE) ne voit
  /// mises à jour que les colonnes portées par l'étape ; `source_ref`, les
  /// antécédents et le niveau visé déjà saisis sont conservés (niveau/cycle ne
  /// sont écrits que s'ils sont fournis).
  /// Une chaîne blanche vaut « vide », pas « renseignée avec des espaces » —
  /// sans quoi la colonne porterait un texte qui se lirait comme une fiche
  /// remplie. Miroir de `normalizeToNull` côté serveur.
  static String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Future<void> insertDraftEnrollment(
    EnrollmentLocalModel enrollment, {
    String? reopenEnrollmentId,
    DraftStage? stage,
  }) async {
    await _db.transaction((txn) async {
      await _writeEnrollmentIn(txn, enrollment, reopenEnrollmentId);
      if (stage != null) {
        await _markStageIn(
          txn,
          stage,
          nowMs: enrollment.updatedAt,
          enrollmentId: enrollment.id,
        );
      }
    });
  }

  Future<void> _writeEnrollmentIn(
    DatabaseExecutor txn,
    EnrollmentLocalModel enrollment,
    String? reopenEnrollmentId,
  ) async {
    if (reopenEnrollmentId != null) {
      await reopenFinalizedDossier(
        txn,
        reopenEnrollmentId,
        nowMs: enrollment.updatedAt,
      );
    }
    final existing = await txn.query(
      'enrollments',
      columns: ['sync_status'],
      where: 'id = ?',
      whereArgs: [enrollment.id],
      limit: 1,
    );
    if (existing.isEmpty) {
      final map = enrollment.toMap()
        ..['sync_status'] = SyncState.draft.dbValue
        ..['medical_notes'] = _blankToNull(enrollment.medicalNotes);
      await txn.insert('enrollments', map);
      return;
    }
    await txn.update(
      'enrollments',
      {
        'student_id': enrollment.studentId,
        'enrollment_type': enrollment.enrollmentType,
        'status': enrollment.status,
        'academic_year_id': enrollment.academicYearId,
        'enrollment_date': enrollment.enrollmentDate,
        if (enrollment.schoolLevelId != null)
          'school_level_id': enrollment.schoolLevelId,
        if (enrollment.schoolLevelGroupId != null)
          'school_level_group_id': enrollment.schoolLevelGroupId,
        // **Omis = conservé, chaîne vide = vidé** — exactement la sémantique
        // du serveur sur ce champ, et pour la même raison : la fiche santé
        // peut avoir été seedée depuis le dossier N-1, et un appelant qui ne
        // la saisit pas (le seed lui-même, une correction d'identité venue
        // d'un chemin qui l'ignore) ne doit pas effacer des allergies sans
        // que personne ne l'ait demandé. La vider reste possible, mais il
        // faut le DIRE.
        if (enrollment.medicalNotes != null)
          'medical_notes': _blankToNull(enrollment.medicalNotes),
        'updated_at': enrollment.updatedAt,
      },
      where: 'id = ? AND sync_status = ?',
      whereArgs: [enrollment.id, SyncState.draft.dbValue],
    );
  }

  /// [_markStageIn] hors d'une écriture de section (assistant v2).
  Future<void> markStage(
    String enrollmentId,
    DraftStage stage, {
    required int nowMs,
  }) => _db.transaction(
    (txn) => _markStageIn(txn, stage, nowMs: nowMs, enrollmentId: enrollmentId),
  );

  /// v2.2 (contrat §4c) : la secrétaire a écarté les élèves proches.
  Future<void> markNotDuplicate(String enrollmentId) => _db.rawUpdate(
    'UPDATE enrollments SET confirmed_not_duplicate = 1 '
    'WHERE id = ? AND sync_status = ?',
    [enrollmentId, SyncState.draft.dbValue],
  );

  /// Pose la dernière étape enregistrée d'un brouillon et, la première fois,
  /// l'instant de son début (F1). Gardé sur `DRAFT` comme toute écriture
  /// d'étape : un dossier confirmé n'a plus d'étape.
  ///
  /// [studentId] sert les étapes qui n'écrivent que l'élève (Adresse,
  /// Tuteurs) : elles visent le brouillon de cet élève.
  Future<void> _markStageIn(
    DatabaseExecutor txn,
    DraftStage stage, {
    required int nowMs,
    String? enrollmentId,
    String? studentId,
  }) async {
    assert((enrollmentId == null) != (studentId == null));
    await txn.rawUpdate(
      'UPDATE enrollments SET draft_stage = ?, '
      'draft_started_at = COALESCE(draft_started_at, ?) '
      'WHERE ${enrollmentId != null ? 'id' : 'student_id'} = ? '
      'AND sync_status = ?',
      [stage.wire, nowMs, enrollmentId ?? studentId, SyncState.draft.dbValue],
    );
  }

  /// Amorce un brouillon **complet** en une transaction (parcours RE/PRE : le
  /// dossier chargé du serveur, ou plus tard de `ref_previous_year_students` /
  /// `ref_pre_enrollments`, est photographié en local avant l'édition par
  /// étape). Ré-entrant : re-seeder rejoue la même photo serveur, les étapes
  /// éditent colonne-à-colonne par-dessus. Garde-fous :
  ///  - une ligne inscription de même id **déjà confirmée** (non-DRAFT) refuse
  ///    le seed (`false`) — on ne réouvre pas silencieusement un dossier parti
  ///    en synchro ;
  ///  - un élève existant **n'est jamais rétrogradé** (sync_status conservé,
  ///    identité rafraîchie) — même règle que les tuteurs (fratrie).
  Future<bool> seedDraft({
    required StudentLocalModel student,
    required EnrollmentLocalModel enrollment,
    required List<ParentDraft> parents,
    required int nowMs,
  }) async {
    return _db.transaction<bool>((txn) async {
      final existingEnrollment = await txn.query(
        'enrollments',
        columns: ['sync_status'],
        where: 'id = ?',
        whereArgs: [enrollment.id],
        limit: 1,
      );
      if (existingEnrollment.isNotEmpty &&
          existingEnrollment.first['sync_status'] != SyncState.draft.dbValue) {
        return false;
      }

      final existingStudent = await txn.query(
        'students',
        columns: ['sync_status'],
        where: 'id = ?',
        whereArgs: [student.id],
        limit: 1,
      );
      final studentStatus =
          existingStudent.isEmpty ||
              existingStudent.first['sync_status'] == SyncState.draft.dbValue
          ? SyncState.draft.dbValue
          : existingStudent.first['sync_status'];
      await txn.insert(
        'students',
        student.toMap()..['sync_status'] = studentStatus,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      // `INSERT OR REPLACE` réécrit la ligne entière : un re-seed (reprise
      // d'un brouillon RE/PRE) garderait sinon une étape et un début effacés.
      final previousDraft = existingEnrollment.isEmpty
          ? null
          : (await txn.query(
              'enrollments',
              columns: ['draft_stage', 'draft_started_at'],
              where: 'id = ?',
              whereArgs: [enrollment.id],
              limit: 1,
            )).first;
      await txn.insert(
        'enrollments',
        enrollment.toMap()
          ..['sync_status'] = SyncState.draft.dbValue
          ..['draft_stage'] = previousDraft?['draft_stage']
          ..['draft_started_at'] = previousDraft?['draft_started_at'] ?? nowMs,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      // RE/PRE : dédup fratrie silencieuse par téléphone (chemin historique,
      // délibérément non concerné par la garde d'unicité de l'étape Tuteurs).
      await replaceStudentGuardiansIn(
        txn,
        student.id,
        parents,
        enforcePhoneUniqueness: false,
      );
      return true;
    });
  }

  /// Ré-ouvre pour correction un dossier **déjà finalisé** : `SYNCED|SYNC_ERROR
  /// → DRAFT` sur l'inscription ET sur l'élève, id conservé.
  ///
  /// C'est ce qui rend un dossier complété modifiable : les UPDATE d'étape sont
  /// gardés sur `DRAFT`, et sans cette bascule ils écriraient **zéro ligne** —
  /// en silence, le guichet croyant avoir corrigé.
  ///
  /// La bascule n'est pas cosmétique, elle protège la correction en cours : le
  /// pull est *write-preserving* et saute toute ligne qui n'est pas `SYNCED`
  /// (`_isProtectedLocalWrite`). Laisser la ligne `SYNCED` pendant l'édition
  /// exposerait chaque champ corrigé à être écrasé par la version serveur au
  /// prochain pull.
  ///
  /// Contrepartie assumée : tant qu'il est `DRAFT`, le dossier sort de la
  /// recherche « élèves réellement inscrits » de la facturation
  /// (`sync_status IN (SYNCED, PENDING_SYNC, SYNC_ERROR)`). C'est pourquoi
  /// l'appel est fait au moment de la **première sauvegarde d'étape**, dans sa
  /// transaction, et pas à l'ouverture de l'écran : consulter un dossier ne
  /// doit pas le sortir de la facturation.
  ///
  /// `PENDING_SYNC` est délibérément exclu : ce dossier est déjà dans la file
  /// d'envoi, sa commande d'outbox est constituée, et le rouvrir ferait diverger
  /// ce qui part de ce qui est en base.
  ///
  /// Le **statut métier** suit la même bascule (`→ IN_PROGRESS`). Il n'est pas
  /// décoratif : c'est lui que l'écran de résumé lit pour décider s'il reste
  /// quelque chose à valider. Le laisser à `COMPLETED` pendant la correction
  /// rendait l'écran incohérent selon l'étape corrigée — l'étape Identité
  /// réécrit la ligne inscription entière (et donc le statut), les autres non :
  /// corriger la seule adresse laissait un dossier déclassé en brouillon que le
  /// résumé proposait toujours de « quitter » au lieu de valider, la correction
  /// restant alors en base sans jamais partir. C'est aussi l'état honnête d'un
  /// dossier rouvert : il est sorti de la facturation, il n'est plus complété.
  ///
  /// Idempotent : sur un dossier déjà `DRAFT`, aucune ligne ne bouge.
  Future<void> reopenFinalizedDossier(
    DatabaseExecutor txn,
    String enrollmentId, {
    required int nowMs,
  }) async {
    const reopenable = [SyncState.synced, SyncState.syncError];
    final placeholders = List.filled(reopenable.length, '?').join(', ');
    final states = [for (final state in reopenable) state.dbValue];

    final rows = await txn.query(
      'enrollments',
      columns: ['student_id'],
      where: 'id = ? AND sync_status IN ($placeholders)',
      whereArgs: [enrollmentId, ...states],
      limit: 1,
    );
    if (rows.isEmpty) return;

    await txn.update(
      'enrollments',
      {
        'sync_status': SyncState.draft.dbValue,
        'status': OfflineEnrollmentStatus.inProgress.apiValue,
        'updated_at': nowMs,
        // Une correction est un nouveau brouillon : elle commence maintenant.
        'draft_stage': null,
        'draft_started_at': nowMs,
      },
      where: 'id = ?',
      whereArgs: [enrollmentId],
    );
    // L'élève ne suit que s'il est lui aussi finalisé : un élève déjà DRAFT
    // (dossier d'une autre année en cours de saisie sur la même tablette) ne
    // doit pas voir son état réécrit par la correction de celui-ci.
    await txn.update(
      'students',
      {'sync_status': SyncState.draft.dbValue, 'updated_at': nowMs},
      where: 'id = ? AND sync_status IN ($placeholders)',
      whereArgs: [rows.first['student_id'], ...states],
    );
  }

  /// UPDATE **partiel colonne-à-colonne** d'un draft élève : n'écrit QUE les
  /// colonnes fournies (jamais un `toMap()` complet, qui écraserait à NULL les
  /// champs pas encore saisis). Gardé sur `sync_status = 'DRAFT'` pour ne jamais
  /// toucher un dossier déjà confirmé.
  ///
  /// [reopenEnrollmentId] : correction d'un dossier déjà finalisé — le dossier
  /// est ré-ouvert **dans la même transaction**, juste avant l'écriture. Les
  /// deux ne peuvent pas être séparés : ré-ouvrir puis écrire en deux temps
  /// laisserait, si la seconde échoue, un dossier déclassé sans la moindre
  /// correction pour le justifier.
  Future<void> updateDraftStudentColumns(
    String studentId,
    Map<String, Object?> columns, {
    required int nowMs,
    String? reopenEnrollmentId,
    DraftStage? stage,
  }) async {
    if (columns.isEmpty) return;
    await _db.transaction((txn) async {
      if (reopenEnrollmentId != null) {
        await reopenFinalizedDossier(txn, reopenEnrollmentId, nowMs: nowMs);
      }
      await txn.update(
        'students',
        {...columns, 'updated_at': nowMs},
        where: 'id = ? AND sync_status = ?',
        whereArgs: [studentId, SyncState.draft.dbValue],
      );
      if (stage != null) {
        await _markStageIn(txn, stage, nowMs: nowMs, studentId: studentId);
      }
    });
  }

  /// UPDATE partiel colonne-à-colonne d'un draft inscription (même garde-fou,
  /// et même ré-ouverture optionnelle que [updateDraftStudentColumns]).
  Future<void> updateDraftEnrollmentColumns(
    String enrollmentId,
    Map<String, Object?> columns, {
    required int nowMs,
    String? reopenEnrollmentId,
    DraftStage? stage,
  }) async {
    if (columns.isEmpty) return;
    await _db.transaction((txn) async {
      if (reopenEnrollmentId != null) {
        await reopenFinalizedDossier(txn, reopenEnrollmentId, nowMs: nowMs);
      }
      await txn.update(
        'enrollments',
        {...columns, 'updated_at': nowMs},
        where: 'id = ? AND sync_status = ?',
        whereArgs: [enrollmentId, SyncState.draft.dbValue],
      );
      if (stage != null) {
        await _markStageIn(
          txn,
          stage,
          nowMs: nowMs,
          enrollmentId: enrollmentId,
        );
      }
    });
  }

  /// Remplace les tuteurs d'un draft (étape Tuteurs) : réétablit les liens
  /// `student_parent` de l'élève et upsert les parents. [enforcePhoneUniqueness]
  /// (true depuis l'étape Tuteurs interactive) bascule sur
  /// `upsertDraftGuardianParent` : téléphone en doublon avec un AUTRE parent
  /// → `ParentPhoneConflictException` (propage hors de la transaction,
  /// rollback automatique) ; tuteur explicitement lié via la recherche
  /// (`ParentDraft.linkedToExisting`) → fiche existante jamais réécrite.
  /// `false` (défaut, [seedDraft] RE/PRE) garde le comportement historique
  /// `upsertParentByPhone` (get-or-create par téléphone, dédup fratrie
  /// silencieuse). Un parent créé naît **DRAFT** ; un parent existant voit ses
  /// champs mis à jour mais **n'est jamais rétrogradé** en DRAFT.
  Future<void> replaceDraftParents(
    String studentId,
    List<ParentDraft> parents, {
    required int nowMs,
    bool enforcePhoneUniqueness = false,
    String? reopenEnrollmentId,
    DraftStage? stage,
  }) async {
    await _db.transaction((txn) async {
      if (reopenEnrollmentId != null) {
        await reopenFinalizedDossier(txn, reopenEnrollmentId, nowMs: nowMs);
      }
      await replaceStudentGuardiansIn(
        txn,
        studentId,
        parents,
        enforcePhoneUniqueness: enforcePhoneUniqueness,
      );
      if (stage != null) {
        await _markStageIn(txn, stage, nowMs: nowMs, studentId: studentId);
      }
    });
  }

  /// Confirmation du draft (étape Résumé) : dans **une transaction**, bascule
  /// DRAFT → PENDING_SYNC sur l'élève, l'inscription et ses tuteurs DRAFT, crée
  /// le document provisoire si absent, et enfile **une** entrée outbox à **id
  /// déterministe** (`outbox-enr-<id>`) → un second appel remplace l'entrée
  /// (idempotent). No-op renvoyant `false` si l'inscription n'est plus en DRAFT
  /// (re-confirmation) ou introuvable ; `true` si la bascule a eu lieu.
  /// [finalStatus] non-null écrit aussi la colonne `status` (PRE → `COMPLETED`) ;
  /// `null` ne la touche pas (NEW/RE restent `IN_PROGRESS` en continu).
  Future<bool> finalizeDraft(
    String enrollmentId, {
    GeneratedDocumentLocalModel? document,
    bool emitDocument = true,
    String? schoolId,
    String? authorId,
    String? finalStatus,
    required int nowMs,
  }) async {
    return _db.transaction<bool>((txn) async {
      final eRows = await txn.query(
        'enrollments',
        where: 'id = ?',
        whereArgs: [enrollmentId],
        limit: 1,
      );
      if (eRows.isEmpty) return false;
      final enrollment = EnrollmentLocalModel.fromMap(eRows.first);
      if (enrollment.syncStatus != SyncState.draft.dbValue) return false;

      final sRows = await txn.query(
        'students',
        where: 'id = ?',
        whereArgs: [enrollment.studentId],
        limit: 1,
      );
      if (sRows.isEmpty) return false;
      final student = StudentLocalModel.fromMap(sRows.first);

      // Tuteurs liés : payload + bascule DRAFT → PENDING_SYNC.
      final parents = await aggregateParentsIn(txn, enrollment.studentId);

      // Document provisoire si demandé et absent.
      if (emitDocument && document != null) {
        final docRows = await txn.query(
          'generated_documents',
          columns: ['id'],
          where: 'enrollment_id = ?',
          whereArgs: [enrollmentId],
          limit: 1,
        );
        if (docRows.isEmpty) {
          await txn.insert(
            'generated_documents',
            document.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      // L'instant de la confirmation au guichet (TDB v2, contrat §1), posé
      // une seule fois : un instant déjà là n'est jamais déplacé.
      final recordedAt =
          enrollment.recordedAt ??
          DateTime.fromMillisecondsSinceEpoch(
            nowMs,
            isUtc: true,
          ).toIso8601String();

      // Un élève déjà connu de l'école (rattaché) lit tout de suite son
      // matricule de l'année, même hors ligne.
      final annual = await annualMatriculationIn(
        txn,
        classic: student.matriculationNumber,
        schoolLevelId: enrollment.schoolLevelId,
      );

      // Bascule élève + inscription.
      await txn.update(
        'students',
        {'sync_status': SyncState.pendingSync.dbValue, 'updated_at': nowMs},
        where: 'id = ?',
        whereArgs: [student.id],
      );
      await txn.update(
        'enrollments',
        {
          'sync_status': SyncState.pendingSync.dbValue,
          'updated_at': nowMs,
          'status': ?finalStatus,
          'recorded_at': recordedAt,
          'annual_matriculation_number': ?annual,
        },
        where: 'id = ?',
        whereArgs: [enrollmentId],
      );

      // Outbox : le payload doit porter le statut POST-bascule (`finalStatus`
      // écrase `status` dans la ligne juste au-dessus) — `enrollment` a été lu
      // avant l'UPDATE et resterait périmé si on le poussait tel quel.
      final outboxEnrollment = EnrollmentLocalModel.fromMap({
        ...eRows.first,
        'status': ?finalStatus,
        'recorded_at': recordedAt,
      });

      // Outbox : 1 agrégat = 1 entrée, id déterministe (idempotence re-confirm).
      await enqueueEnrollmentAggregate(
        txn,
        enrollment: outboxEnrollment,
        student: student,
        parents: parents,
        emitDocument: emitDocument,
        outboxEntryId: aggregateEntryId(enrollmentId),
        schoolId: schoolId,
        authorId: authorId,
        nowMs: nowMs,
      );
      return true;
    });
  }
}
