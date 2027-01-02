import 'dart:convert';

import 'package:school_app_flutter/core/database/schema/teacher_programme_schema.dart';
import 'package:school_app_flutter/core/database/schema/classroom_attendance_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/payroll_dashboard_cache_schema.dart';
import 'package:school_app_flutter/core/database/schema/treasury_snapshots_schema.dart';
import 'package:school_app_flutter/core/database/schema/boutique_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/receipt_book_schema.dart';
import 'package:school_app_flutter/core/database/schema/recovery_follow_up_schema.dart';
import 'package:school_app_flutter/core/database/schema/student_document_schema.dart';
import 'package:school_app_flutter/core/database/schema/reenrollment_batch_schema.dart';
import 'package:school_app_flutter/core/database/schema/auth_offline_schema.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/app_database.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/enrollment_finance_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/academics_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/attendance_justification_schema.dart';
import 'package:school_app_flutter/core/database/schema/evaluation_depot_schema.dart';
import 'package:school_app_flutter/core/database/schema/boutique_dashboard_cache_schema.dart';
import 'package:school_app_flutter/core/database/schema/bulletins_cache_schema.dart';
import 'package:school_app_flutter/core/database/schema/recouvrement_dashboard_cache_schema.dart';
import 'package:school_app_flutter/core/database/schema/enrollment_dashboard_cache_schema.dart';
import 'package:school_app_flutter/core/database/schema/enrollment_dossier_event_schema.dart';
import 'package:school_app_flutter/core/database/schema/expense_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/finance_v2_schema.dart';
import 'package:school_app_flutter/core/database/schema/results_dashboard_cache_schema.dart';
import 'package:school_app_flutter/core/database/schema/class_journal_schema.dart';
import 'package:school_app_flutter/core/database/schema/cote_saisie_schema.dart';
import 'package:school_app_flutter/core/database/schema/course_programme_schema.dart';
import 'package:school_app_flutter/core/database/schema/editique_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/enrollment_level_correction_schema.dart';
import 'package:school_app_flutter/core/database/schema/enrollment_suspension_schema.dart';
import 'package:school_app_flutter/core/database/schema/payment_corrections_schema.dart';
import 'package:school_app_flutter/core/database/schema/payroll_payments_schema.dart';
import 'package:school_app_flutter/core/database/schema/payroll_schema.dart';
import 'package:school_app_flutter/core/database/schema/staff_attendance_schema.dart';
import 'package:school_app_flutter/core/database/schema/staff_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/student_attendance_v2_schema.dart';
import 'package:school_app_flutter/core/database/schema/student_photo_schema.dart';
import 'package:school_app_flutter/core/database/schema/ticket_print_jobs_schema.dart';
import 'package:school_app_flutter/core/database/schema/class_timetable_schema.dart';
import 'package:school_app_flutter/core/database/schema/classroom_movement_schema.dart';
import 'package:school_app_flutter/core/database/schema/school_calendar_schema.dart';
import 'package:school_app_flutter/core/database/schema/treasury_schema.dart';
import 'package:school_app_flutter/core/database/table_schema.dart';
import 'package:school_app_flutter/core/database/schema/journal_review_schema.dart';

part 'tenant_migrations_evaluation.dart';
part 'tenant_migrations_parent_portal.dart';
part 'tenant_migrations_payroll_v2.dart';
part 'tenant_migrations_presence.dart';
part 'tenant_migrations_programme.dart';
part 'tenant_migrations_suspension.dart';

/// Escalier d'un fichier d'ÉCOLE (`school_<id>.db`).
///
/// Un fichier d'école neuf naît en v49 : il ne passe jamais par ici. Seule la
/// base héritée ADOPTÉE arrive en dessous — en v48, ou plus bas si le poste a
/// sauté des versions. Elle repasse alors par l'escalier hérité, sur le schéma
/// COMPLET (elle porte encore les tables de l'appareil), avant le palier v49.
///
/// Les paliers suivants d'une école s'ajoutent ici, `if (upTo(n))`, jamais
/// dans l'escalier hérité : celui-ci est clos à la v48.
Future<void> migrateTenantDatabase(
  DatabaseExecutor db,
  int oldVersion, {
  int newVersion = AppConstants.offlineDbSchemaVersion,
}) async {
  bool upTo(int version) => oldVersion < version && version <= newVersion;

  if (oldVersion < AppConstants.legacyOfflineDbSchemaVersion) {
    await migrateOfflineDatabase(
      db,
      oldVersion,
      buildOfflineSchema(),
      newVersion: AppConstants.legacyOfflineDbSchemaVersion,
    );
  }
  if (upTo(49)) {
    await _returnDeviceTables(db);
  }
  if (upTo(50)) {
    await _addTillPhone(db);
  }
  if (upTo(51)) {
    await _addAnnualMatriculationNumber(db);
  }
  if (upTo(52)) {
    await _expenseValidationCircuit(db);
  }
  if (upTo(53)) {
    await _addTicketCopies(db);
  }
  if (upTo(54)) {
    await _paymentCorrections(db);
  }
  if (upTo(55)) {
    await _createTables(db, staffOfflineTables);
  }
  if (upTo(56)) {
    await _createTables(db, staffAttendanceTables);
  }
  if (upTo(57)) {
    await _createTables(db, payrollTables);
  }
  if (upTo(58)) {
    await _studentAttendanceV2(db);
  }
  if (upTo(59)) {
    await _createTables(db, studentPhotoTables);
  }
  if (upTo(60)) {
    await _addStudentPhotoThumbnailSha(db);
  }
  if (upTo(61)) {
    await _courseProgramme(db);
  }
  if (upTo(62)) {
    await _evaluationSujet(db);
  }
  if (upTo(63)) {
    await _createTables(db, enrollmentSuspensionTables);
  }
  if (upTo(64)) {
    await _createTables(db, classJournalTables);
  }
  if (upTo(65)) {
    await _createTables(db, boutiqueDashboardCacheTables);
  }
  if (upTo(66)) {
    await _parentPortalStaffSide(db);
  }
  if (upTo(67)) {
    await _repullBoutiqueSales(db);
  }
  if (upTo(68)) {
    await _payrollV2(db);
  }
  if (upTo(69)) {
    await _payrollWideSettings(db);
  }
  if (upTo(70)) {
    await _createTables(db, ticketPrintJobsTables);
  }
  if (upTo(71)) {
    await _addReceiptEmissionDay(db);
  }
  if (upTo(72)) {
    await _addColumnIfTable(db, 'generated_documents', 'verification_url');
  }
  if (upTo(73)) {
    await _addColumnIfTable(
      db,
      'generated_documents',
      'edition',
      type: 'INTEGER',
    );
  }
  if (upTo(74)) {
    await _createTables(db, payrollDeductionTables);
  }
  if (upTo(75)) {
    await _addDeductionTypeFields(db);
  }
  if (upTo(76)) {
    for (final column in const [
      'legal_deductions_enabled',
      'salary_advances_enabled',
      'staff_loans_enabled',
    ]) {
      await _addColumnIfTable(
        db,
        'ref_payroll_settings',
        column,
        type: 'INTEGER',
      );
    }
  }
  if (upTo(77)) {
    await _createTables(db, coteSaisieTables);
  }
  if (upTo(78)) {
    await _addColumnIfTable(db, 'ref_cote_cours', 'id');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_ref_cote_cours_id ON ref_cote_cours(id)',
    );
  }
  if (upTo(79)) {
    await _createTables(db, enrollmentLevelCorrectionTables);
  }
  if (upTo(80)) {
    await _createTables(db, treasuryTables);
  }
  if (upTo(81)) {
    await _addSaleReceiptTicketFields(db);
  }
  if (upTo(82)) {
    await _addColumnIfTable(db, 'payment_allocations', 'level_correction_id');
    await _repullPayments(db);
  }
  if (upTo(83)) {
    await _createTables(db, schoolCalendarTables);
    // `catalog_level_code` arrive par le référentiel Inscription, un bundle
    // relu en entier à chaque tirage (toujours 200) : la colonne se remplit au
    // tirage suivant, sans re-tirage forcé.
    await _addColumnIfTable(db, 'ref_school_levels', 'catalog_level_code');
  }
  if (upTo(84)) {
    // Les grilles par cycle (EDT-1) et les minutes des séances (EDT-3).
    await _createTables(db, [refTimeGridsTable]);
    await _addColumnIfTable(db, 'ref_time_slots', 'time_grid_id');
    await _addColumnIfTable(
      db,
      'ref_recurring_sessions',
      'start_minute',
      type: 'INTEGER',
    );
    await _addColumnIfTable(
      db,
      'ref_recurring_sessions',
      'end_minute',
      type: 'INTEGER',
    );
    await _repullScheduleReference(db);
  }
  if (upTo(85)) {
    // L'emploi du temps par classe (EDT-2, EDT-6) et la salle de la classe.
    await _createTables(db, classTimetableTables);
    await _addColumnIfTable(db, 'ref_classrooms', 'room');
    await _repullClassrooms(db);
  }
  if (upTo(86)) {
    // Les remplacements nationaux du calendrier (contrat du 2026-11-20).
    await _addColumnIfTable(
      db,
      'cal_framework_items',
      'replaceable',
      type: 'INTEGER NOT NULL DEFAULT 0',
    );
    await _addColumnIfTable(db, 'cal_frameworks', 'document_file_name');
    await _addColumnIfTable(
      db,
      'cal_frameworks',
      'document_size_bytes',
      type: 'INTEGER',
    );
    await _addColumnIfTable(db, 'cal_frameworks', 'document_uploaded_at');
    await _addColumnIfTable(db, 'school_calendar_events', 'replaces_item_id');
    await _repullCalendarFramework(db);
  }
  if (upTo(87)) {
    // Recouvrement v2 : la photo hors ligne du tableau de bord, calculé par
    // le serveur. Création pure, sans reprise.
    await _createTables(db, recouvrementDashboardCacheTables);
  }
  if (upTo(88)) {
    // Les intitulés des colonnes de notes (migration back V229) : les motifs
    // de chaque grille et le rang des sous-périodes dans l'année. Aucun
    // curseur n'est touché : son existence dit aussi « référentiel prêt »
    // (Mes cours hors ligne, pour chaque compte). Le tirage se répare seul :
    // sans grille pour ses lignes de barème, il n'envoie pas d'ETag.
    await _createTables(db, [refGrilleTable]);
    await _addColumnIfTable(db, 'ref_sous_periode', 'rang', type: 'INTEGER');
  }
  if (upTo(89)) {
    await _expenseDeclaration(db);
  }
  if (upTo(90)) {
    await _reenrollmentCohortV1(db);
  }
  if (upTo(91)) {
    await _guardianPhonesV1(db);
  }
  if (upTo(92)) {
    // Réinscription par classe (R23) : les lignes d'un lot, en attente puis
    // tranchées ; l'issue N-1 posée à la main (R24). La cohorte porte le lien
    // vers l'inscription N-1 : son marqueur s'efface pour la re-tirer.
    await _createTables(db, reenrollmentBatchTables);
    await _addColumnIfTable(
      db,
      'ref_previous_year_students',
      'previous_enrollment_id',
    );
    await _forgetCohortMarker(db);
  }
  if (upTo(93)) {
    // Pièces jointes du dossier de l'élève (R10). Création pure.
    await _createTables(db, studentDocumentTables);
  }
  if (upTo(94)) {
    // R9 : la source de « Ancien élève » descend avec l'école. Le marqueur du
    // référentiel s'efface pour qu'il se re-tire en entier avec elle.
    await _addColumnIfTable(db, 'ref_school', 'former_student_source');
    final hasSyncMeta = (await db.rawQuery(
      'PRAGMA table_info(sync_meta)',
    )).isNotEmpty;
    if (hasSyncMeta) {
      await db.execute(
        'DELETE FROM sync_meta '
        "WHERE resource LIKE 'enrollment_referential%'",
      );
    }
  }
  if (upTo(95)) {
    // Pièces jointes v2 : la classe d'un bulletin. Le flux
    // `student.documents` descend désormais : rien à oublier, il part de zéro.
    for (final column in ['school_level_id', 'level_key', 'level_name']) {
      await _addColumnIfTable(db, 'student_documents', column);
    }
  }
  if (upTo(96)) {
    await _tenderCashDayV1(db);
  }
  if (upTo(97)) {
    // Résultats ▸ Bulletins : les listes et les PDF déjà ouverts, gardés.
    // Deux tables neuves, vides : rien à redescendre.
    await _createTables(db, bulletinsCacheTables);
  }
  if (upTo(98)) {
    // Résultats ▸ Tableau de bord : la dernière réponse par question, gardée
    // pour la lecture hors ligne. Table neuve, vide : rien à redescendre.
    await _createTables(db, resultsDashboardCacheTables);
  }
  if (upTo(99)) {
    // Recouvrement v3 (§ 1.5) : la règle présélectionnée par l'école descend
    // avec elle. Le marqueur du référentiel s'efface pour qu'il se re-tire.
    await _addColumnIfTable(db, 'ref_school', 'default_recovery_rule');
    final hasSyncMeta = (await db.rawQuery(
      'PRAGMA table_info(sync_meta)',
    )).isNotEmpty;
    if (hasSyncMeta) {
      await db.execute(
        'DELETE FROM sync_meta '
        "WHERE resource LIKE 'enrollment_referential%'",
      );
    }
  }
  if (upTo(100)) {
    // Recouvrement v3 (§ 2) : marques « à renvoyer » et promesses de
    // paiement. Création pure ; leurs flux partent de zéro.
    await _createTables(db, recoveryFollowUpTables);
  }
  // ── Branche v2 : les paliers repartent de 200 (cf. CLAUDE.md) ──────────────
  if (upTo(200)) {
    // TDB Inscriptions v2 (contrat §1) : l'instant de la confirmation au
    // guichet. Nullable, aucune reprise : une inscription confirmée avant ce
    // palier garde une heure inconnue.
    await _addColumnIfTable(db, 'enrollments', 'recorded_at');
  }
  if (upTo(201)) {
    // TDB Inscriptions v2 (Q3) : la photo hors ligne de la vue d'ensemble.
    // Création pure, sans reprise.
    await _createTables(db, enrollmentDashboardCacheTables);
  }
  if (upTo(202)) {
    // Première inscription v2 (F1) : la dernière étape enregistrée d'un
    // brouillon et l'instant de son début, pour « Brouillon · étape n/8 ·
    // commencé hier » et la reprise à la bonne étape. Locales, jamais
    // poussées ; nullables, aucune reprise (un ancien brouillon reprend à la
    // première étape).
    await _addColumnIfTable(db, 'enrollments', 'draft_stage');
    await _addColumnIfTable(
      db,
      'enrollments',
      'draft_started_at',
      type: 'INTEGER',
    );
  }
  if (upTo(203)) {
    await _dossierV2(db);
  }
  // v204-v205 : jamais livrés (voir AppConstants).
  if (upTo(206)) {
    // Première inscription v2.2 (contrat §4c) : la secrétaire a écarté les
    // élèves proches ; poussé en `student.confirmedNotDuplicate`. Locale
    // jusqu'au push, faux pour toute ligne déjà là.
    await _addColumnIfTable(
      db,
      'enrollments',
      'confirmed_not_duplicate',
      type: 'INTEGER NOT NULL DEFAULT 0',
    );
  }
  if (upTo(207)) {
    await _financesV2(db);
  }
  if (upTo(208)) {
    // Encaissement v2 (avenant A2 du contrat Finances v2) : le taux exact
    // d'une ligne de perçu, que six décimales ne tiennent pas — le taux
    // inverse d'un frais en francs réglé en dollars (0.000350877193).
    // Nullable, aucune reprise : toute ligne antérieure tient en micro-unités.
    await _addColumnIfTable(db, 'payment_tenders', 'rate_text');
  }
  if (upTo(209)) {
    await _resultatsV2ReglesCommunes(db);
  }
  if (upTo(210)) {
    await _boutiqueV2(db);
  }
  if (upTo(211)) {
    await _expensesV2(db);
  }
  if (upTo(212)) {
    await _expenseRecurrences(db);
  }
  if (upTo(213)) {
    // RH · Personnel v2 : le matricule provisoire d'une fiche créée ici, et
    // la création interrompue. Rien à reprendre.
    await _addColumnIfTable(db, 'staff_members', 'provisional_number');
    await _createTables(db, const [staffMemberDraftsTable]);
  }
  if (upTo(214)) {
    // Trésorerie v2 : les dernières réponses du serveur, datées.
    await _createTables(db, treasurySnapshotsTables);
  }
  if (upTo(215)) {
    // RH · Présences v2 : les absences que l'on a choisi de retenir, et la
    // pièce jointe d'une justification.
    await _createTables(db, const [
      hrAbsenceRetentionsTable,
      staffAttendanceDocumentsTable,
    ]);
  }
  // v216 : palier de l'appareil.
  if (upTo(217)) {
    await _classesV2(db);
  }
  if (upTo(218)) {
    await _repullSchoolCalendars(db);
  }
  if (upTo(219)) {
    await _coursesV2(db);
  }
  if (upTo(220)) {
    await _payrollPayments(db);
  }
  if (upTo(221)) {
    // Paie v2 : les dernières réponses du tableau de bord, datées.
    await _createTables(db, payrollDashboardCacheTables);
  }
  if (upTo(222)) {
    await _resendRefusedProgramme(db);
  }
  if (upTo(223)) {
    await _teacherProgrammes(db);
  }
  if (upTo(224)) {
    await _createTables(db, reachedGoalTables);
  }
  if (upTo(225)) {
    await _createTables(db, journalReviewTables);
  }
  if (upTo(226)) {
    await _stoppedCourses(db);
  }
  if (upTo(227)) {
    await _directionEvaluations(db);
  }
}

/// v227 — Cours v2, la direction crée et modifie une évaluation : la note part
/// avec le maximum vu à la saisie, et l'évaluation dit ce que la direction y a
/// fait. Une version d'avant a pu la tirer sans le savoir : elles se re-tirent.
Future<void> _directionEvaluations(DatabaseExecutor db) async {
  await _addColumnIfTable(db, 'note_evaluation', 'max_points', type: 'REAL');
  for (final column in const [
    'direction_gesture',
    'direction_by',
    'direction_at',
  ]) {
    await _addColumnIfTable(db, 'evaluation', column);
  }
  final hasMeta = await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'",
  );
  if (hasMeta.isNotEmpty) {
    await db.execute(
      'UPDATE sync_meta SET cursor = NULL '
      "WHERE resource LIKE 'academics\\_evaluations%' ESCAPE '\\'",
    );
  }
}

/// v226 — Cours v2, « Arrêter un cours ». Une version d'avant a pu tirer un
/// cours arrêté sans le savoir : les cours se re-tirent (lecture seule).
Future<void> _stoppedCourses(DatabaseExecutor db) async {
  await _addColumnIfTable(db, 'ref_cours', 'arrete_le');
  final hasMeta = await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'",
  );
  if (hasMeta.isEmpty) return;
  await db.execute(
    "DELETE FROM sync_meta WHERE resource = 'academics_cours' "
    "OR substr(resource, 1, 16) = 'academics_cours@'",
  );
}

/// v219 — Cours v2 : brouillon, annonce et fiche modifiable d'une évaluation,
/// motif d'une note corrigée, règle datée du journal. Une version antérieure a
/// pu recevoir un brouillon sans le savoir : les évaluations se re-tirent.
Future<void> _coursesV2(DatabaseExecutor db) async {
  await _createTables(db, const [refJournalRuleTable]);
  const flag = 'INTEGER NOT NULL DEFAULT 0';
  for (final (column, type) in const [
    ('brouillon', flag),
    ('annonce_le', 'INTEGER'),
    ('source_evaluation_id', 'TEXT'),
    ('variante', flag),
    ('cadre_pending', 'TEXT'),
    ('cadre_updated_at', 'INTEGER'),
    ('cadre_rejection_code', 'TEXT'),
    ('annonce_pending', 'TEXT'),
    ('annonce_updated_at', 'INTEGER'),
    ('annonce_rejection_code', 'TEXT'),
  ]) {
    await _addColumnIfTable(db, 'evaluation', column, type: type);
  }
  await _addColumnIfTable(db, 'note_evaluation', 'motif_correction');
  final hasMeta = await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'",
  );
  if (hasMeta.isNotEmpty) {
    await db.execute(
      'UPDATE sync_meta SET cursor = NULL '
      "WHERE resource LIKE 'academics\\_evaluations%' ESCAPE '\\'",
    );
  }
}

/// v217 — Classes v2 : les mouvements d'un niveau, et ce que le membre et la
/// classe portent de plus. Les deux flux oublient leur curseur : ils se
/// re-tirent en entier et les champs neufs arrivent sur les lignes déjà là.
Future<void> _classesV2(DatabaseExecutor db) async {
  await _createTables(db, classroomMovementTables);
  const members = 'ref_classroom_members';
  for (final column in const [
    'placement',
    'annual_matriculation_number',
    'movement_id',
  ]) {
    await _addColumnIfTable(db, members, column);
  }
  await _addColumnIfTable(db, members, 'placed_at', type: 'INTEGER');
  await _addColumnIfTable(db, 'classroom_transfers', 'movement_id');
  await _addColumnIfTable(db, 'ref_classrooms', 'teacher_sex');
  Future<bool> exists(String table) async =>
      (await db.rawQuery('PRAGMA table_info($table)')).isNotEmpty;
  if (await exists(members)) {
    await db.execute(_ifNotExists(kRefMembersStudentIndexSql));
  }
  // Un transfert v1 refusé restait « en attente » pour toujours et masquait la
  // vraie classe : seuls ceux que la file porte encore attendent.
  if (await exists('classroom_transfers') && await exists('outbox')) {
    await db.execute(
      "DELETE FROM classroom_transfers WHERE sync_status <> 'SYNCED' "
      'AND movement_id IS NULL AND id NOT IN (SELECT aggregate_id FROM outbox '
      "WHERE status = 'PENDING' AND aggregate_id IS NOT NULL)",
    );
  }
  // Le curseur seul : `synced_at` dit que l'effectif est déjà descendu, et les
  // statistiques de présence s'y fient hors ligne.
  if (await exists('sync_meta')) {
    await db.execute(
      'UPDATE sync_meta SET cursor = NULL WHERE '
      "resource IN ('classrooms', 'classroom_members') "
      "OR resource LIKE 'classrooms@%' OR resource LIKE 'classrooms:%' "
      "OR resource LIKE 'classroom_members@%' "
      "OR resource LIKE 'classroom_members:%'",
    );
  }
}

/// v218 — Agenda & Horaires v2. Une version antérieure ignorait la pierre
/// tombale d'un brouillon supprimé, et son curseur l'a dépassée : les
/// brouillons s'effacent et tout se tire de nouveau. Les calendriers publiés,
/// que rien ne supprime, restent lisibles hors ligne ; les gestes en attente ou
/// refusés restent aussi.
Future<void> _repullSchoolCalendars(DatabaseExecutor db) async {
  Future<bool> has(String table) async => (await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
    [table],
  )).isNotEmpty;

  if (await has('school_calendars')) {
    if (await has('school_calendar_events')) {
      await db.execute(
        "DELETE FROM school_calendar_events WHERE sync_status = 'SYNCED' "
        'AND calendar_id NOT IN '
        "(SELECT id FROM school_calendars WHERE status = 'PUBLISHED')",
      );
    }
    await db.execute(
      "DELETE FROM school_calendars WHERE status <> 'PUBLISHED'",
    );
  }
  if (await has('sync_meta')) {
    await db.execute(
      'DELETE FROM sync_meta WHERE resource IN '
      "('calendar_calendars', 'calendar_events') "
      "OR resource LIKE 'calendar\\_calendars@%' ESCAPE '\\' "
      "OR resource LIKE 'calendar\\_events@%' ESCAPE '\\'",
    );
  }
}

/// v212 — Dépenses récurrentes (contrat §10.2). Une version antérieure a pu
/// recevoir des séries sans les lire : les dépenses oublient leur curseur.
Future<void> _expenseRecurrences(DatabaseExecutor db) async {
  for (final column in const [
    'recurrence_id',
    'recurrence_due_date',
    'recurrence_frequency',
    'recurrence_next_due_date',
    'recurrence_stopped_at',
    'recurrence_wanted',
    'recurrence_skips_pending',
  ]) {
    await _addColumnIfTable(db, 'expenses', column);
  }
  await _addColumnIfTable(
    db,
    'expenses',
    'recurrence_stop_pending',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  final hasSyncMeta = (await db.rawQuery(
    'PRAGMA table_info(sync_meta)',
  )).isNotEmpty;
  if (hasSyncMeta) {
    await db.execute("DELETE FROM sync_meta WHERE resource LIKE 'expenses@%'");
  }
}

/// v210 — Boutique v2 (contrat `BOUTIQUE_V2_CONTRAT_BACK`) : le stock par
/// produit et taille, les gestes de stock et les remises du poste, et ce que
/// l'article, la vente, la ligne et le perçu portent de plus.
///
/// Le référentiel et les ventes oublient leur curseur : ils se re-tirent en
/// entier, et les champs neufs arrivent sur les lignes déjà connues.
Future<void> _boutiqueV2(DatabaseExecutor db) async {
  await _createTables(db, boutiqueV2Tables);
  const articles = 'ref_boutique_articles';
  await _addColumnIfTable(db, articles, 'product_id');
  for (final (column, type) in const [
    ('active', 'INTEGER NOT NULL DEFAULT 1'),
    ('stock_tracked', 'INTEGER NOT NULL DEFAULT 0'),
    ('size_scheme', "TEXT NOT NULL DEFAULT 'NONE'"),
    ('alert_threshold', 'INTEGER NOT NULL DEFAULT 5'),
  ]) {
    await _addColumnIfTable(db, articles, column, type: type);
  }
  for (final column in const [
    'cancelled_at',
    'cancelled_by_name',
    'cancellation_reason_code',
    'cancellation_note',
  ]) {
    await _addColumnIfTable(db, 'boutique_sales', column);
  }
  await _addColumnIfTable(
    db,
    'boutique_sale_lines',
    'delivered_quantity',
    type: 'INTEGER',
  );
  await _addColumnIfTable(
    db,
    'boutique_sale_tenders',
    'rounding_in_cents',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  await _addColumnIfTable(db, 'boutique_sale_tenders', 'rate_text');
  await _addColumnIfTable(
    db,
    'boutique_sales',
    'change_given_in_cents',
    type: 'INTEGER',
  );
  final hasSyncMeta = (await db.rawQuery(
    'PRAGMA table_info(sync_meta)',
  )).isNotEmpty;
  if (hasSyncMeta) {
    await db.execute(
      "DELETE FROM sync_meta WHERE resource LIKE 'boutique_sales%' "
      "OR resource LIKE 'enrollment_referential%'",
    );
  }
}

/// v209 — Résultats v2, règles communes (contrat
/// `RESULTATS_V2_REGLES_COMMUNES`) : absent, dispensé, « C'est juste » et cours
/// sans examen.
///
/// Les curseurs des cours et des cotes repartent de zéro : une version d'avant a
/// pu tirer ces lignes en ignorant leurs champs neufs, et le delta ne les
/// rendrait plus. Sans perte, ces deux flux sont en lecture seule.
Future<void> _resultatsV2ReglesCommunes(DatabaseExecutor db) async {
  const flag = 'INTEGER NOT NULL DEFAULT 0';
  await _addColumnIfTable(db, 'cote_saisie', 'server_statut');
  await _addColumnIfTable(db, 'cote_saisie', 'server_verifiee', type: flag);
  await _addColumnIfTable(db, 'cote_saisie', 'statut_calcule');
  await _addColumnIfTable(db, 'cote_saisie', 'draft_statut');
  await _addColumnIfTable(db, 'cote_saisie', 'draft_verifiee', type: flag);
  await _addColumnIfTable(db, 'ref_cote_cours', 'statut');
  await _addColumnIfTable(db, 'ref_cours', 'sans_examen');
  final hasMeta = await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'",
  );
  if (hasMeta.isEmpty) return;
  await db.execute(
    "DELETE FROM sync_meta WHERE resource = 'academics_cours' "
    "OR substr(resource, 1, 16) = 'academics_cours@' "
    "OR substr(resource, 1, 16) = 'academics_cotes:'",
  );
}

/// v211 — Dépenses v2 (contrat `DEPENSES_V2_CONTRAT_BACK`) : la famille des
/// types (§1.4), les champs que la dépense descend en plus (§2.2) et la photo
/// du tableau de bord (§5).
///
/// Dépenses et référentiel oublient leur curseur : sans cela, les lignes déjà
/// connues resteraient sans numéro de bon ni date de dépôt.
Future<void> _expensesV2(DatabaseExecutor db) async {
  await _createTables(db, const [expenseOverviewCacheTable]);
  // Le lot d'un versement de salaire (§4) ; aucune reprise.
  await _addColumnIfTable(db, 'payroll_disbursements', 'batch_id');
  for (final column in const [
    'family_code',
    'family_label',
    'family_short_label',
    'family_accounts',
  ]) {
    await _addColumnIfTable(db, 'ref_expense_types', column);
  }
  await _addColumnIfTable(
    db,
    'ref_expense_types',
    'family_sort_order',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  for (final column in const [
    'submitted_at',
    'disbursement_slip_number',
    'insufficient_funds_reason',
  ]) {
    await _addColumnIfTable(db, 'expenses', column);
  }
  await _addColumnIfTable(
    db,
    'expenses',
    'self_approved',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  await _addColumnIfTable(db, 'expenses', 'attachments');
  final hasSyncMeta = (await db.rawQuery(
    'PRAGMA table_info(sync_meta)',
  )).isNotEmpty;
  if (hasSyncMeta) {
    await db.execute(
      "DELETE FROM sync_meta WHERE resource LIKE 'expenses@%' "
      "OR resource LIKE 'enrollment_referential%'",
    );
  }
}

/// v207 — Finances v2 (contrat `FINANCES_V2_CONTRAT_BACK`) : les frais et le
/// rang de chaque échéance (§1.1, §1.4), la révision rétroactive d'une créance
/// et les remboursements à faire (§1.6), le mobile money au guichet, le lien du
/// payeur et la monnaie rendue (§2.2, §2.3, §2.5), l'arrondi d'un tender, et
/// la photo du tableau de bord (§3.1).
///
/// Le barème, les créances et les versements oublient leur curseur : ils se
/// re-tirent en entier, et le frais, le rang et les reports arrivent sur les
/// lignes déjà connues.
Future<void> _financesV2(DatabaseExecutor db) async {
  await _createTables(db, financeV2Tables);
  for (final column in const ['fee_item_id']) {
    await _addColumnIfTable(db, 'ref_fee_tariffs', column);
    await _addColumnIfTable(db, 'student_charges', column);
  }
  for (final table in const ['ref_fee_tariffs', 'student_charges']) {
    await _addColumnIfTable(db, table, 'installment_rank', type: 'INTEGER');
    await _addColumnIfTable(db, table, 'installment_count', type: 'INTEGER');
  }
  await _addColumnIfTable(
    db,
    'ref_fee_tariffs',
    'archived',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  await _addColumnIfTable(db, 'student_charges', 'revised_at');
  for (final column in const [
    'external_reference',
    'mobile_money_operator',
    'payer_relationship',
    'change_given',
  ]) {
    await _addColumnIfTable(db, 'payments', column);
  }
  await _addColumnIfTable(db, 'payment_allocations', 'revision_id');
  await _addColumnIfTable(db, 'payment_allocations', 'refund_due_id');
  await _addColumnIfTable(
    db,
    'payment_tenders',
    'rounding_in_cents',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  final hasSyncMeta = (await db.rawQuery(
    'PRAGMA table_info(sync_meta)',
  )).isNotEmpty;
  if (hasSyncMeta) {
    await db.execute(
      "DELETE FROM sync_meta WHERE resource LIKE 'finance_student_charges%' "
      "OR resource LIKE 'finance_payments%' "
      "OR resource LIKE 'enrollment_referential%'",
    );
  }
}

/// v203 — Dossier d'un élève v2 (contrat `INSCRIPTION_DOSSIER_V2`) : la
/// première scolarisation et l'auteur de la confirmation sur l'inscription,
/// les sections et l'instant d'un enregistrement local pas encore accusé
/// (locales, jamais poussées), le journal du dossier, et l'auteur des
/// désactivations, des pièces et de la photo.
///
/// `first_schooling` vaut faux pour une ligne déjà là, jusqu'à sa nouvelle
/// descente. Les flux qui portent les nouveaux champs (inscriptions —
/// hydratant et delta —, désactivations, pièces, photos) oublient leur
/// curseur : ils se re-tirent en entier, et le drapeau comme les auteurs
/// arrivent sur les lignes déjà connues. Les lignes en attente ne sont pas
/// touchées par le re-tirage.
Future<void> _dossierV2(DatabaseExecutor db) async {
  await _addColumnIfTable(
    db,
    'enrollments',
    'first_schooling',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  await _addColumnIfTable(db, 'enrollments', 'confirmed_by_id');
  await _addColumnIfTable(db, 'enrollments', 'confirmed_by_name');
  await _addColumnIfTable(db, 'enrollments', 'dossier_pending_sections');
  await _addColumnIfTable(
    db,
    'enrollments',
    'dossier_saved_at',
    type: 'INTEGER',
  );
  await _createTables(db, enrollmentDossierEventTables);
  for (final column in const [
    'suspended_by_user_id',
    'suspended_by_user_name',
    'reactivated_by_user_id',
    'reactivated_by_user_name',
  ]) {
    await _addColumnIfTable(db, 'enrollment_suspensions', column);
  }
  await _addColumnIfTable(db, 'student_documents', 'created_by_id');
  await _addColumnIfTable(db, 'student_documents', 'created_by_name');
  await _addColumnIfTable(db, 'student_photos', 'updated_by_id');
  await _addColumnIfTable(db, 'student_photos', 'updated_by_name');
  final hasMeta = await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'",
  );
  if (hasMeta.isNotEmpty) {
    // Clés exactes des curseurs : `enrollment_snapshots` (hydratant) et
    // `enrollments` (delta), non scopés ; les trois autres `…@école`.
    await db.execute(
      'DELETE FROM sync_meta '
      "WHERE resource IN ('enrollment_snapshots', 'enrollments') "
      "OR resource LIKE 'enrollment_suspensions@%' "
      "OR resource LIKE 'student_documents@%' "
      "OR resource LIKE 'student_photos@%'",
    );
  }
}

/// v96 — le doublon possible d'un versement (audit FAC-11,
/// `payments.possible_duplicate_of`) et la journée de caisse de chaque ligne
/// d'encaissement (audit FAC-05) :
/// `cash_day` (`yyyy-MM-dd`, nulle hors caisse), `after_closure`, et
/// `cash_day_known` — vrai seulement quand le serveur l'a dite. Une ligne
/// encore locale, ou descendue avant ce palier, n'en sait rien : la tablette
/// retombe alors sur l'ancien affichage. Le curseur des versements s'efface
/// pour que l'historique redescende avec ses journées.
Future<void> _tenderCashDayV1(DatabaseExecutor db) async {
  await _addColumnIfTable(db, 'payment_tenders', 'cash_day');
  await _addColumnIfTable(
    db,
    'payment_tenders',
    'after_closure',
    type: 'INTEGER',
  );
  await _addColumnIfTable(
    db,
    'payment_tenders',
    'cash_day_known',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  // Carnet de reçus (audit FAC-01) : les plages de cette tablette.
  await _createTables(db, receiptBookTables);
  // Doublon possible entre tablettes (audit FAC-11), posé par le serveur.
  await _addColumnIfTable(db, 'payments', 'possible_duplicate_of');
  // Le numéro du carnet pris par ce versement (FAC-01), envoyé au serveur.
  await _addColumnIfTable(db, 'payments', 'receipt_number_sent');
  // Carnet de reçus (audit FAC-01) : le drapeau de l'école, re-tiré avec le
  // référentiel (son marqueur s'efface plus bas).
  await _addColumnIfTable(
    db,
    'ref_school',
    'receipt_book_numbering',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  // QR signé (audit FAC-13) : la base de la page de vérification, propre à
  // chaque environnement — jamais devinée par la tablette.
  await _addColumnIfTable(db, 'ref_school', 'receipt_verify_base_url');
  final hasSyncMeta = (await db.rawQuery(
    'PRAGMA table_info(sync_meta)',
  )).isNotEmpty;
  if (hasSyncMeta) {
    await db.execute(
      "DELETE FROM sync_meta WHERE resource LIKE 'finance_payments%' "
      "OR resource LIKE 'enrollment_referential%'",
    );
  }
}

/// v91 — tuteurs, refonte Inscriptions v1 (R11-R13) : numéros secondaires,
/// tuteur principal stocké par élève, et la note « à vérifier » qu'un accusé
/// pose sur un dossier dont un numéro appartenait déjà à un autre parent.
///
/// Aucun tuteur principal n'est déduit pour l'existant : l'écran retombe sur
/// le premier tuteur tant qu'aucun n'est désigné, comme le serveur.
Future<void> _guardianPhonesV1(DatabaseExecutor db) async {
  await _createTables(db, [parentSecondaryPhonesTable]);
  await _addColumnIfTable(
    db,
    'student_parent',
    'primary_guardian',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  final hasLinks = (await db.rawQuery(
    'PRAGMA table_info(student_parent)',
  )).isNotEmpty;
  if (hasLinks) {
    await db.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS ux_primary_guardian_per_student '
      'ON student_parent(student_id) WHERE primary_guardian = 1',
    );
  }
  await _addColumnIfTable(db, 'enrollments', 'review_note');
}

/// v90 — réinscription, refonte Inscriptions v1 : la cohorte N-1 porte sa
/// classe, l'issue N-1 (ajourné), « dernière classe », l'inscription de
/// l'année cible, et le reste dû ligne par frais. Le marqueur de la cohorte
/// est effacé pour qu'elle se re-tire avec ces champs.
Future<void> _reenrollmentCohortV1(DatabaseExecutor db) async {
  const table = 'ref_previous_year_students';
  await _addColumnIfTable(db, table, 'previous_classroom_name');
  await _addColumnIfTable(db, table, 'outcome');
  await _addColumnIfTable(
    db,
    table,
    'adjourned',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  await _addColumnIfTable(
    db,
    table,
    'last_level',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  await _addColumnIfTable(db, table, 'reenrolled_enrollment_id');
  await _createTables(db, [refPreviousYearBalanceLinesTable]);
  await _forgetCohortMarker(db);
}

/// Efface le marqueur « cohorte complète » : la cohorte se re-tire en entier
/// au prochain cycle, avec les champs qu'un palier vient d'ajouter.
Future<void> _forgetCohortMarker(DatabaseExecutor db) async {
  final hasSyncMeta = (await db.rawQuery(
    'PRAGMA table_info(sync_meta)',
  )).isNotEmpty;
  if (hasSyncMeta) {
    await db.execute(
      'DELETE FROM sync_meta '
      "WHERE resource LIKE 'enrollment_reenrollment_cohort%'",
    );
  }
}

/// v89 — la dépense **déclarée** et son visa (DEPENSES_PLAN partie III).
/// Ajout en fin de table : toute dépense existante est une demande
/// d'autorisation, ce que dit le défaut de `mode` — sauf celles qu'un poste
/// d'avant la v3 aurait tirées sans comprendre, d'où le re-tirage.
Future<void> _expenseDeclaration(DatabaseExecutor db) async {
  const columns = <String, String>{
    'mode': "TEXT NOT NULL DEFAULT 'AUTHORIZATION'",
    'visa_status': 'TEXT',
    'visa_by_id': 'TEXT',
    'visa_by_name': 'TEXT',
    'visa_at': 'TEXT',
    'flag_reason': 'TEXT',
    'disbursed_at': 'TEXT',
    'cash_day': 'TEXT',
    'after_closure': 'INTEGER NOT NULL DEFAULT 0',
    'voucher_id': 'TEXT',
    'voucher_content_type': 'TEXT',
    'voucher_size_bytes': 'INTEGER',
    'voucher_uploaded_at': 'TEXT',
  };
  for (final entry in columns.entries) {
    await _addColumnIfTable(db, 'expenses', entry.key, type: entry.value);
  }
  // Un poste d'avant la v3 a pu tirer des déclarations faites ailleurs, et
  // les ranger en demandes d'autorisation (il ignorait `mode`). Le flux des
  // dépenses (`expenses@école`) repart donc de zéro : le re-tirage ne pose
  // que la famille serveur sur une ligne en attente, et rend leur mode aux
  // déclarations.
  final hasMeta = await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'",
  );
  if (hasMeta.isNotEmpty) {
    await db.execute(
      "DELETE FROM sync_meta WHERE resource = 'expenses' "
      "OR resource LIKE 'expenses@%'",
    );
  }
}

/// v86 — les cadres déjà connus n'ont ni `replaceable` ni document, et un
/// remplacement posé par un poste déjà à jour a pu descendre ici sans sa
/// cible (colonne absente) : les flux `calendar_framework` et
/// `calendar_events` (exacts ou scopés `…@école`) repartent de zéro ; les
/// lignes en attente ne sont pas touchées par le re-tirage.
Future<void> _repullCalendarFramework(DatabaseExecutor db) async {
  final hasMeta = await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'",
  );
  if (hasMeta.isEmpty) return;
  await db.execute(
    'DELETE FROM sync_meta WHERE resource IN '
    "('calendar_framework', 'calendar_events') "
    "OR resource LIKE 'calendar\\_framework@%' ESCAPE '\\' "
    "OR resource LIKE 'calendar\\_events@%' ESCAPE '\\'",
  );
}

/// v85 — les classes déjà connues n'ont pas de salle : le flux des classes est
/// en keyset, une classe inchangée ne redescendrait jamais. Son curseur (et
/// lui seul : `classrooms` exact ou scopé `classrooms@…`, jamais
/// `classroom_members`) repart de zéro ; le re-tirage patche ligne à ligne.
Future<void> _repullClassrooms(DatabaseExecutor db) async {
  final hasMeta = await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'",
  );
  if (hasMeta.isEmpty) return;
  await db.execute(
    "DELETE FROM sync_meta WHERE resource = 'classrooms' "
    "OR resource LIKE 'classrooms@%' OR resource LIKE 'classrooms\\_%' ESCAPE '\\'",
  );
}

/// v84 — les créneaux et les séances déjà connus n'ont ni grille ni minutes :
/// leurs curseurs et leurs drapeaux d'amorçage (`…_bootstrap`, scopés ou non)
/// repartent de zéro ; le re-tirage les patche ligne à ligne.
Future<void> _repullScheduleReference(DatabaseExecutor db) async {
  final hasMeta = await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'",
  );
  if (hasMeta.isEmpty) return;
  for (final resource in ['schedule_time_slots', 'schedule_sessions']) {
    await db.execute('DELETE FROM sync_meta WHERE substr(resource, 1, ?) = ?', [
      resource.length,
      resource,
    ]);
  }
}

/// v82 — `payment_allocations.level_correction_id` : la marque d'une ligne de
/// transfert posée par une correction de niveau (lot F du back). Additif,
/// nullable.
///
/// **Le curseur des versements repart de zéro.** Un poste resté en v81 quand
/// le serveur passe à F3 range une ligne de transfert comme une imputation
/// ordinaire — son DTO ignore la marque — et son curseur la dépasse. Sans
/// re-tirage, le ticket et le détail du versement garderaient une ligne
/// négative. Le re-tirage patche ligne à ligne (`toPullPatch`) : rien de ce
/// que le poste sait n'est perdu.
Future<void> _repullPayments(DatabaseExecutor db) async {
  final hasMeta = await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'",
  );
  if (hasMeta.isEmpty) return;
  await db.execute(
    "DELETE FROM sync_meta WHERE resource = 'finance_payments' "
    "OR substr(resource, 1, 17) = 'finance_payments@'",
  );
}

/// v81 — le jour d'émission et l'URL de vérification du reçu de vente (`RV`),
/// que le ticket boutique imprime comme celui de perception : « Date : » le
/// jour d'émission, le QR en pied.
///
/// Additif, nullable, **aucune reprise** : sans ces valeurs, le ticket imprime
/// la date de la vente et sort sans QR, comme avant. Garde de table et de
/// colonne, même raison qu'à la v72.
Future<void> _addSaleReceiptTicketFields(DatabaseExecutor db) async {
  await _addColumnIfTable(db, 'boutique_sales', 'receipt_emitted_on');
  await _addColumnIfTable(db, 'boutique_sales', 'receipt_verification_url');
}

/// Escalier de `device.db`. Né en v49 : aucun palier en dessous, et les
/// suivants de l'appareil s'ajouteront ici.
Future<void> migrateDeviceDatabase(
  DatabaseExecutor db,
  int oldVersion, {
  int newVersion = AppConstants.offlineDbSchemaVersion,
}) async {
  bool upTo(int version) => oldVersion < version && version <= newVersion;

  if (upTo(63)) {
    await _admitEnrollmentSheetInEditiqueCache(db);
  }
  if (upTo(72)) {
    await _addColumnIfTable(db, 'editique_cache_entries', 'verification_url');
  }
  if (upTo(73)) {
    await _admitReceiptEditionsInEditiqueCache(db);
  }
  if (upTo(216)) {
    await _accountMemberships(db);
  }
}

/// v216 — un compte, plusieurs écoles : `auth_local_membership` et l'école de
/// la session ouverte. Personne n'est déconnecté : le profil connu donne la
/// première ligne de chacun.
Future<void> _accountMemberships(DatabaseExecutor db) async {
  await _createTables(db, const [authLocalMembershipTable, accountCacheTable]);
  await _addColumnIfTable(db, 'auth_local_session', 'school_id');
  await _addColumnIfTable(
    db,
    'auth_local_session',
    'choosing_school',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  final known = await db.rawQuery('PRAGMA table_info(auth_local_user)');
  if (known.isEmpty) return;
  for (final statement in authMembershipBackfillSql) {
    await db.execute(statement);
  }
}

/// v73 — la numérotation par édition (V200 du back) : un reçu remplaçant
/// reprend le numéro de celui qu'il remplace. L'index unique sur le numéro
/// faisait confondre les deux pièces, et la nouvelle héritait de l'annulation
/// et des octets de l'ancienne. Il ne vaut plus que pour les pièces sans
/// identifiant. Aucune reprise : le numéro y était encore unique.
Future<void> _admitReceiptEditionsInEditiqueCache(DatabaseExecutor db) async {
  const table = 'editique_cache_entries';
  final info = await db.rawQuery('PRAGMA table_info($table)');
  if (info.isEmpty) return;
  await _addColumnIfTable(db, table, 'edition', type: 'INTEGER');
  await db.execute('DROP INDEX IF EXISTS idx_editique_cache_number');
  await db.execute(
    'CREATE UNIQUE INDEX idx_editique_cache_number '
    'ON $table(school_id, document_number) WHERE document_id IS NULL',
  );
  await db.execute(
    'CREATE INDEX IF NOT EXISTS idx_editique_cache_number_lookup '
    'ON $table(school_id, document_number)',
  );
}

/// v72 — l'URL de vérification du reçu scellé, que le ticket imprime en QR
/// (révision de D-4, 2026-10-30) : `generated_documents.verification_url` côté
/// école (accusé, récupération), `editique_cache_entries.verification_url`
/// côté appareil (delta éditique, pour un versement encaissé ailleurs).
///
/// Additif, nullable, **aucune reprise** : sans URL, le ticket sort sans QR,
/// comme avant. Garde de table et de colonne, même raison qu'à la v53.
Future<void> _addColumnIfTable(
  DatabaseExecutor db,
  String table,
  String column, {
  String type = 'TEXT',
}) async {
  final info = await db.rawQuery('PRAGMA table_info($table)');
  if (info.isEmpty) return;
  if (info.any((row) => row['name'] == column)) return;
  await db.execute('ALTER TABLE $table ADD COLUMN $column $type');
}

/// v75 — la fiche complète d'une rubrique. Sans devise ni montant, une rubrique
/// déjà rangée ne retient rien tant que le socle ne l'a pas redescendue.
Future<void> _addDeductionTypeFields(DatabaseExecutor db) async {
  const table = 'payroll_deduction_types';
  await _addColumnIfTable(db, table, 'code', type: "TEXT NOT NULL DEFAULT ''");
  await _addColumnIfTable(db, table, 'description');
  await _addColumnIfTable(
    db,
    table,
    'currency',
    type: "TEXT NOT NULL DEFAULT ''",
  );
  await _addColumnIfTable(
    db,
    table,
    'default_amount_in_cents',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
}

/// v71 — `generated_documents.emitted_on`, le jour d'émission du reçu scellé.
///
/// Le ticket définitif imprime ce jour en date principale, comme le PDF scellé :
/// le numéro croît avec lui, donc la pile du jour reste continue quel que soit
/// le nombre de postes. Il arrive par l'accusé (`documents[].emittedAt`) ou par
/// la récupération du reçu (`X-Document-Emitted-At`). Additif, nullable :
/// **aucune reprise** — sans lui, le ticket garde la date de saisie, comme
/// avant.
///
/// ⚠️ Garde de table et de colonne, même raison qu'à la v53.
Future<void> _addReceiptEmissionDay(DatabaseExecutor db) async {
  final info = await db.rawQuery('PRAGMA table_info(generated_documents)');
  if (info.isEmpty) return;
  if (info.any((row) => row['name'] == 'emitted_on')) return;
  await db.execute(
    'ALTER TABLE generated_documents ADD COLUMN emitted_on TEXT',
  );
}

/// v51 — `enrollments.annual_matriculation_number`.
///
/// Le matricule classique ne change jamais ; l'annuel reprend son préfixe et ses
/// six chiffres et **remplace l'année par le code catalogue du niveau** où
/// l'élève est inscrit cette année-là (`CF-2026-000018` en P4 →
/// `CF-P4-000018`). Il suit donc l'élève d'un niveau à l'autre.
///
/// ⚠️ **Il appartient à l'INSCRIPTION, pas à l'élève** — d'où cette colonne-ci
/// plutôt qu'une sur `students` : un élève à deux inscriptions en a deux, et
/// toute lecture est scopée à une année.
///
/// 🔴 **Ce n'est PAS une clé.** La séquence à six chiffres repart à 1 chaque
/// année civile : deux élèves d'un même niveau peuvent la partager. Jamais de
/// recherche, de déduplication ni de jointure dessus — le matricule classique
/// et les UUID restent les seuls identifiants. Aucun index ici, délibérément :
/// en poser un inviterait à s'en servir.
///
/// **Aucune reprise de données.** La colonne naît vide et se remplit par le
/// pull, au fil des inscriptions modifiées. La re-hydratation des inscriptions
/// déjà synchronisées est un geste SÉPARÉ, qui ne part qu'après le déploiement
/// serveur — cf. `MATRICULE_ANNUEL_PLAN.md` §11.1.
///
/// ⚠️ Garde de colonne, même raison qu'à la v50 : une base héritée adoptée
/// repasse par cet escalier.
Future<void> _addAnnualMatriculationNumber(DatabaseExecutor db) async {
  final info = await db.rawQuery('PRAGMA table_info(enrollments)');
  if (info.any((row) => row['name'] == 'annual_matriculation_number')) return;
  await db.execute(
    'ALTER TABLE enrollments ADD COLUMN annual_matriculation_number TEXT',
  );
}

/// v54 — la correction d'un versement : la table `payment_corrections`,
/// `payments.replaces_payment_id` et ce que le serveur dit d'une annulation
/// (`cancelled_by_name`, `cancellation_reason[_code]`,
/// `cancellation_cash_moved`) — plan « Correction d'un versement hors ligne ».
///
/// Création pure, **aucune reprise** : aucune correction n'existe avant ce
/// palier, et le lien de remplacement se remplit par le geste ou par le pull.
///
/// ⚠️ Gardes de table et de colonne, même raison qu'aux v50 et v53 : une base
/// héritée adoptée repasse par cet escalier, et une base sans `payments` le
/// traverse sans lever.
Future<void> _paymentCorrections(DatabaseExecutor db) async {
  await db.execute(
    paymentCorrectionsTable.createTableSql.replaceFirst(
      'CREATE TABLE payment_corrections',
      'CREATE TABLE IF NOT EXISTS payment_corrections',
    ),
  );
  for (final sql in kPaymentCorrectionsIndexSql) {
    await db.execute(_ifNotExists(sql));
  }
  final info = await db.rawQuery('PRAGMA table_info(payments)');
  if (info.isEmpty) return;
  const columns = {
    'replaces_payment_id': 'TEXT',
    // Ce que le serveur dit d'une annulation (B5) : qui, pourquoi, et si de
    // l'argent a changé de main. Lu pour l'écran, jamais pour un solde.
    'cancelled_by_name': 'TEXT',
    'cancellation_reason': 'TEXT',
    'cancellation_reason_code': 'TEXT',
    'cancellation_cash_moved': 'INTEGER',
  };
  final existing = {for (final row in info) row['name'] as String};
  for (final column in columns.entries) {
    if (existing.contains(column.key)) continue;
    await db.execute(
      'ALTER TABLE payments ADD COLUMN ${column.key} ${column.value}',
    );
  }
  await db.execute(_ifNotExists(kPaymentsReplacesIndexSql));
}

/// v55 — le fichier du personnel ; v56 — le Pointage du personnel ; v57 — la
/// Paie du personnel ; v59 — la photo de l'élève ; v70 — les tickets à
/// imprimer (continuité des tickets RC). Tables
/// neuves, création pure.
///
/// ⚠️ Gardes `IF NOT EXISTS`, même raison qu'à la v54 : une base héritée
/// adoptée repasse par cet escalier.
Future<void> _createTables(
  DatabaseExecutor db,
  List<TableSchema> tables,
) async {
  for (final table in tables) {
    await db.execute(
      table.createTableSql.replaceFirst(
        'CREATE TABLE ${table.name}',
        'CREATE TABLE IF NOT EXISTS ${table.name}',
      ),
    );
    for (final sql in table.createIndexSql) {
      await db.execute(_ifNotExists(sql));
    }
  }
}

String _ifNotExists(String createIndexSql) => createIndexSql.replaceFirstMapped(
  RegExp('^CREATE (UNIQUE )?INDEX '),
  (m) => 'CREATE ${m[1] ?? ''}INDEX IF NOT EXISTS ',
);

/// v53 — `ref_school.ticket_copies`, le nombre d'exemplaires d'un ticket que
/// le sélecteur d'imprimante propose d'office (`TICKET_COPIES_PLAN.md`, lot 2).
///
/// Même forme que la v50 : additif, facultatif, `null` tant que le serveur ne
/// le sert pas — le poste applique alors un exemplaire, comme avant. **Aucune
/// reprise** : le référentiel est renvoyé en entier à chaque pull.
///
/// ⚠️ Garde de colonne, même raison qu'à la v50 — et garde de TABLE : une base
/// qui n'a jamais porté le référentiel d'Inscription traverse le palier sans
/// lever, comme la v52 le fait pour une base sans registre des dépenses. Le
/// schéma vivant crée la colonne avec la table.
Future<void> _addTicketCopies(DatabaseExecutor db) async {
  final info = await db.rawQuery('PRAGMA table_info(ref_school)');
  if (info.isEmpty) return;
  if (info.any((row) => row['name'] == 'ticket_copies')) return;
  await db.execute('ALTER TABLE ref_school ADD COLUMN ticket_copies INTEGER');
}

/// v50 — `ref_school.till_phone`, le numéro de la CAISSE.
///
/// Distinct de `phone`, qui est le téléphone de l'établissement : sur le ticket
/// les deux s'impriment désormais en deux lignes nommées, « Tél. Promoteur » et
/// « Tél. caisse ». Un seul numéro nu laissait le parent deviner lequel appeler
/// pour une question de paiement.
///
/// Additif et facultatif des deux côtés : le champ arrive `null` tant que le
/// serveur ne le sert pas, et le gabarit tait une ligne vide. **Aucune reprise
/// de données** — le référentiel est renvoyé en ENTIER à chaque pull, donc la
/// colonne se remplit d'elle-même au prochain cycle, sans curseur à toucher.
///
/// ⚠️ Garde de colonne : SQLite refuse un `ADD COLUMN` sur une colonne
/// existante, et une base héritée adoptée repasse par cet escalier.
///
/// ⚠️ Ce numéro a été ATTRIBUÉ, pas réservé. Si un autre lot fusionne avant,
/// c'est celui qui fusionne en SECOND qui renumérote — la règle posée à la v47,
/// et le trou brûlé de la v24 dit pourquoi on ne réattribue jamais.
Future<void> _addTillPhone(DatabaseExecutor db) async {
  final info = await db.rawQuery('PRAGMA table_info(ref_school)');
  if (info.any((row) => row['name'] == 'till_phone')) return;
  await db.execute('ALTER TABLE ref_school ADD COLUMN till_phone TEXT');
}

/// v60 — l'empreinte de la vignette d'une photo d'élève. Gardée comme la v50 :
/// une base créée en v60 porte déjà la colonne.
Future<void> _addStudentPhotoThumbnailSha(DatabaseExecutor db) async {
  final info = await db.rawQuery('PRAGMA table_info(student_photos)');
  if (info.any((row) => row['name'] == 'thumbnail_sha256')) return;
  await db.execute(
    'ALTER TABLE student_photos ADD COLUMN thumbnail_sha256 TEXT',
  );
}

/// v49 — la base adoptée rend à l'appareil ce qui lui appartient.
///
/// L'éclatement l'a déjà recopié dans `device.db` (MULTI_ECOLE_PLAN.md §10.3).
/// Le garder ici laisserait deux copies de la session diverger, et un DAO mal
/// câblé lirait la mauvaise sans que rien ne le signale.
///
/// DDL inline, jamais lu du schéma vivant. La session avant le compte : elle le
/// référence, et les clés étrangères sont actives.
Future<void> _returnDeviceTables(DatabaseExecutor db) async {
  await db.execute('DROP TABLE IF EXISTS auth_local_session');
  await db.execute('DROP TABLE IF EXISTS auth_local_user');
  await db.execute('DROP TABLE IF EXISTS editique_cache_entries');
  // Les curseurs du catalogue éditique sont partis avec son index ; le marqueur
  // d'école de sa garde n'a plus d'objet sous la coexistence.
  await db.execute(
    "DELETE FROM sync_meta WHERE resource = 'editique_cache_school' "
    "OR substr(resource, 1, 18) = 'editique_documents'",
  );
}

/// v67 — les ventes boutique redescendent une fois, avec leur numéro de reçu.
///
/// Le delta porte `receiptNumber` depuis l'alignement du back, mais le poste
/// l'ignorait : chaque vente déjà tirée garde en base un numéro `NULL`, et sa
/// fiche une référence `PROV-` — pendant que le tableau de bord, lu sur le
/// serveur, montre le numéro définitif. Le curseur les a dépassées ; seul un
/// pull complet les rapporte.
///
/// Sans perte : le pull relit ce que le poste seul sait (trace d'impression,
/// numéro réclamé, nom figé des élèves) avant de réécrire. La clé est suffixée
/// par l'école (`boutique_sales@<école>`) ; la forme nue est effacée aussi.
Future<void> _repullBoutiqueSales(DatabaseExecutor db) async {
  // Une base sans curseurs n'a rien tiré : rien à faire re-tirer.
  final hasMeta = await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'",
  );
  if (hasMeta.isEmpty) return;
  await db.execute(
    "DELETE FROM sync_meta WHERE resource = 'boutique_sales' "
    "OR substr(resource, 1, 15) = 'boutique_sales@'",
  );
}

/// v52 — la dépense devient une **demande** soumise à décision.
///
/// Six colonnes portent la décision, la pression du demandeur et la fraîcheur
/// du fil ; une table neuve porte le fil lui-même. DDL inline, jamais lu du
/// schéma vivant ; chaque ajout est gardé pour que le palier se rejoue sans
/// dommage.
///
/// **Renommage défensif** des deux statuts de la V1 : le serveur a vérifié
/// qu'aucune dépense n'existe en base (D11 close), mais un `count(*)` distant
/// ne dit rien des bases locales des postes de développement — et une ligne
/// au statut inconnu se lirait « en attente » sur un écran qui la croirait
/// non décidée. `UNPAID` valait « engagée, reste à payer » : c'est
/// `APPROVED`. `PAID` ne bouge pas.
Future<void> _expenseValidationCircuit(DatabaseExecutor db) async {
  const columns = {
    'decided_by_id': 'TEXT',
    'decided_by_name': 'TEXT',
    'decided_at': 'TEXT',
    'decision_reason': 'TEXT',
    'reminder_count': 'INTEGER NOT NULL DEFAULT 0',
    'last_message_at': 'TEXT',
  };
  final existing = {
    for (final row in await db.rawQuery('PRAGMA table_info(expenses)'))
      row['name'] as String,
  };
  // Table absente : rien à monter, fil compris — une base sans registre des
  // dépenses n'a pas de demande à faire discuter.
  if (existing.isEmpty) return;
  for (final column in columns.entries) {
    if (existing.contains(column.key)) continue;
    await db.execute(
      'ALTER TABLE expenses ADD COLUMN ${column.key} ${column.value}',
    );
  }
  await db.execute(
    "UPDATE expenses SET status = 'APPROVED' WHERE status = 'UNPAID'",
  );
  await _expenseThread(db);
}

/// Le fil d'une demande — table neuve du palier 52.
///
/// Append-only, uuid client : c'est le patron du fil de la Discipline, sans
/// son défaut — la fraîcheur du fil vit dans `expenses.last_message_at`, pas
/// dans l'horloge d'arbitrage du contenu, et un message ne fera donc jamais
/// perdre une décision à l'arbitrage.
///
/// `IF NOT EXISTS` sur la table **et** sur son index : le palier se rejoue sur
/// une base déjà montée, et une base créée à neuf porte déjà les deux.
Future<void> _expenseThread(DatabaseExecutor db) async {
  await db.execute('''
    CREATE TABLE IF NOT EXISTS expense_messages (
      id TEXT PRIMARY KEY,
      school_id TEXT NOT NULL,
      expense_id TEXT NOT NULL,
      body TEXT NOT NULL,
      act TEXT,
      author_id TEXT,
      author_name TEXT,
      created_at TEXT NOT NULL,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC'
    )
  ''');
  await db.execute(
    'CREATE INDEX IF NOT EXISTS idx_expense_messages_thread '
    'ON expense_messages(expense_id, created_at)',
  );
}
