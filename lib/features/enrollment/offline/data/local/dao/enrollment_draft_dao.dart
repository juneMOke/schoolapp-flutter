import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_dao_support.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_models.dart';

/// Écritures **DRAFT incrémentales** du wizard offline-first (M1) : chaque étape
/// persiste un brouillon local ; la finalisation bascule DRAFT → PENDING_SYNC et
/// enfile l'agrégat outbox.
class EnrollmentDraftDao {
  final Database _db;

  const EnrollmentDraftDao(this._db);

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
        columns: ['sync_status'],
        where: 'id = ?',
        whereArgs: [student.id],
        limit: 1,
      );
      if (existing.isEmpty) {
        final map = student.toMap()..['sync_status'] = SyncState.draft.dbValue;
        await txn.insert('students', map);
        return;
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
      await _replaceParentsIn(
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
      await _replaceParentsIn(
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

  /// Corps partagé du remplacement des tuteurs (étape Tuteurs et [seedDraft]).
  Future<void> _replaceParentsIn(
    DatabaseExecutor txn,
    String studentId,
    List<ParentDraft> parents, {
    required bool enforcePhoneUniqueness,
  }) async {
    // Au plus un désigné, vérifié AVANT d'écrire quoi que ce soit — pour la
    // raison détaillée sur [AmbiguousEmergencyContactException] : sous
    // `INSERT OR REPLACE`, l'index unique partiel ne refuserait pas la seconde
    // désignation, il ferait disparaître le lien de la première.
    final designatedCount = parents
        .where((draft) => draft.emergencyContact == true)
        .length;
    if (designatedCount > 1) {
      throw AmbiguousEmergencyContactException(studentId, designatedCount);
    }

    // Tuteur principal, R13 et R14 : contradictions internes à la saisie,
    // refusées avant toute écriture (sous `INSERT OR REPLACE`, l'index
    // partiel du tuteur principal supprimerait le lien en conflit).
    // Le semis RE/PRE (sans garde téléphone) garde sa dédup fratrie
    // silencieuse : seule l'étape Tuteurs se voit opposer R13/R14.
    _checkGuardianContradictions(parents, inputGuards: enforcePhoneUniqueness);

    // **Lu AVANT la purge.** Ce remplacement efface tous les liens de l'élève
    // pour les réécrire : sans cette photo, un draft qui ne dit rien du contact
    // d'urgence (`null`) effacerait la désignation en place à chaque passage
    // sur l'étape Tuteurs. « Ne rien dire » doit valoir « ne touche à rien »
    // ici comme sur le fil.
    final previousLinks = await txn.query(
      'student_parent',
      columns: const ['parent_id', 'emergency_contact', 'primary_guardian'],
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
    final previousDesignation = <String, bool>{
      for (final link in previousLinks)
        link['parent_id'] as String:
            (link['emergency_contact'] as int? ?? 0) != 0,
    };
    final previousPrimary = <String, bool>{
      for (final link in previousLinks)
        link['parent_id'] as String:
            (link['primary_guardian'] as int? ?? 0) != 0,
    };

    // **Lue AVANT la purge, elle aussi**, et pour une raison voisine : c'est la
    // seule clé qui reste à un tuteur SANS NUMÉRO (v45). Interrogée après le
    // `delete`, elle ne verrait plus aucun tuteur, la règle de nom ne
    // rapprocherait jamais rien, et chaque passage sur l'étape Tuteurs
    // recréerait une fiche.
    final studentGuardians = [
      for (final row in await txn.rawQuery(
        'SELECT p.id, p.first_name, p.last_name, p.surname, p.phone_number '
        '  FROM student_parent sp '
        '  JOIN parents p ON p.id = sp.parent_id '
        ' WHERE sp.student_id = ?',
        [studentId],
      ))
        StudentGuardianSnapshot(
          id: row['id'] as String,
          firstName: (row['first_name'] as String?) ?? '',
          lastName: (row['last_name'] as String?) ?? '',
          surname: row['surname'] as String?,
          phoneNumber: row['phone_number'] as String?,
        ),
    ];

    await txn.delete(
      'student_parent',
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
    final primaryChosen = parents.any((d) => d.primaryGuardian == true);
    for (final draft in parents) {
      final resolvedId = enforcePhoneUniqueness
          ? await upsertDraftGuardianParent(
              txn,
              draft.parent,
              linkedToExisting: draft.linkedToExisting,
              asDraft: true,
              secondaryPhones: draft.secondaryPhones,
            )
          : await upsertParentByPhone(
              txn,
              draft.parent,
              asDraft: true,
              studentGuardians: studentGuardians,
            );
      final designated =
          draft.emergencyContact ?? previousDesignation[resolvedId] ?? false;
      // Un `true` explicite ailleurs démote ce tuteur ; `null` garde ce qui
      // était en base, sauf si un autre vient d'être désigné.
      final primary = switch (draft.primaryGuardian) {
        final bool flag => flag,
        null => !primaryChosen && (previousPrimary[resolvedId] ?? false),
      };
      await txn.insert('student_parent', {
        'student_id': studentId,
        'parent_id': resolvedId,
        'relationship_type': draft.relationshipType,
        'emergency_contact': designated ? 1 : 0,
        'primary_guardian': primary ? 1 : 0,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  /// R13 entre deux tuteurs d'un même élève, R14 (même fiche deux fois) et
  /// « au plus un tuteur principal ».
  static void _checkGuardianContradictions(
    List<ParentDraft> parents, {
    required bool inputGuards,
  }) {
    if (parents.where((d) => d.primaryGuardian == true).length > 1) {
      throw const GuardianInputContradictionException(
        GuardianInputContradictionException.multiplePrimary,
      );
    }
    if (!inputGuards) return;
    final ids = <String>{};
    for (final draft in parents) {
      if (!ids.add(draft.parent.id)) {
        throw const GuardianInputContradictionException(
          GuardianInputContradictionException.duplicateGuardian,
        );
      }
    }
    final seen = <String>[];
    for (final draft in parents) {
      final own = <String>[];
      for (final raw in [draft.parent.phoneNumber, ...draft.secondaryPhones]) {
        final phone = raw?.trim() ?? '';
        if (phone.isEmpty) continue;
        if (seen.any((other) => PhoneNumberFormat.sameNumber(other, phone))) {
          throw GuardianInputContradictionException(
            GuardianInputContradictionException.sharedPhone,
            phone: phone,
          );
        }
        own.add(phone);
      }
      seen.addAll(own);
    }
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
      final linkRows = await txn.query(
        'student_parent',
        where: 'student_id = ?',
        whereArgs: [enrollment.studentId],
      );
      final parents = <ParentPayload>[];
      for (final link in linkRows) {
        final pRows = await txn.query(
          'parents',
          where: 'id = ?',
          whereArgs: [link['parent_id']],
          limit: 1,
        );
        if (pRows.isEmpty) continue;
        final parent = ParentLocalModel.fromMap(pRows.first);
        if (parent.syncStatus == SyncState.draft.dbValue) {
          await txn.update(
            'parents',
            {'sync_status': SyncState.pendingSync.dbValue},
            where: 'id = ?',
            whereArgs: [parent.id],
          );
        }
        parents.add(
          ParentPayload(
            clientId: parent.id,
            firstName: parent.firstName,
            lastName: parent.lastName,
            surname: parent.surname,
            phoneNumber: parent.phoneNumber,
            email: parent.email,
            relationshipType: (link['relationship_type'] as String?) ?? 'OTHER',
            // **La base est projetée telle quelle : `1 → true`, `0 → false`.**
            //
            // Elle ne distingue pas « jamais désigné » de « désignation
            // retirée » — les deux valent 0 — et une projection en `true` ou
            // rien perdait donc le retrait au dernier saut avant le fil : la
            // case décochée à l'écran, le lien local à 0, et le serveur qui
            // garde son désigné jusqu'à ce que le pull suivant le remette.
            //
            // Envoyer `false` ne risque pas d'écraser une désignation faite
            // ailleurs : l'agrégat porte la liste COMPLÈTE des tuteurs de
            // l'élève, c'est une image entière, pas une retouche partielle.
            // Le tri-état reste utile en amont — `ParentDraft.emergencyContact`
            // à `null` veut dire « cette étape n'en parle pas » et laisse la
            // valeur en base intacte — mais ici, la base a déjà tranché.
            emergencyContact: (link['emergency_contact'] as int? ?? 0) != 0,
            secondaryPhones: await secondaryPhonesOf(txn, parent.id),
            primaryGuardian: (link['primary_guardian'] as int? ?? 0) != 0,
          ),
        );
      }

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
        outboxEntryId: 'outbox-enr-$enrollmentId',
        schoolId: schoolId,
        authorId: authorId,
        nowMs: nowMs,
      );
      return true;
    });
  }
}
