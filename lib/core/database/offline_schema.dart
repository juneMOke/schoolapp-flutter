import 'package:school_app_flutter/core/database/schema/teacher_programme_schema.dart';
import 'package:school_app_flutter/core/database/schema/receipt_book_schema.dart';
import 'package:school_app_flutter/core/database/schema/recovery_follow_up_schema.dart';
import 'package:school_app_flutter/core/database/schema/student_document_schema.dart';
import 'package:school_app_flutter/core/database/schema/reenrollment_batch_schema.dart';
import 'package:school_app_flutter/core/database/schema/academics_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/attendance_justification_schema.dart';
import 'package:school_app_flutter/core/database/schema/evaluation_depot_schema.dart';
import 'package:school_app_flutter/core/database/schema/auth_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/boutique_dashboard_cache_schema.dart';
import 'package:school_app_flutter/core/database/schema/bulletins_cache_schema.dart';
import 'package:school_app_flutter/core/database/schema/recouvrement_dashboard_cache_schema.dart';
import 'package:school_app_flutter/core/database/schema/enrollment_dashboard_cache_schema.dart';
import 'package:school_app_flutter/core/database/schema/enrollment_dossier_event_schema.dart';
import 'package:school_app_flutter/core/database/schema/finance_v2_schema.dart';
import 'package:school_app_flutter/core/database/schema/results_dashboard_cache_schema.dart';
import 'package:school_app_flutter/core/database/schema/boutique_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/classroom_attendance_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/configuration_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/class_journal_schema.dart';
import 'package:school_app_flutter/core/database/schema/cote_saisie_schema.dart';
import 'package:school_app_flutter/core/database/schema/course_programme_schema.dart';
import 'package:school_app_flutter/core/database/schema/editique_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/enrollment_finance_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/enrollment_level_correction_schema.dart';
import 'package:school_app_flutter/core/database/schema/enrollment_suspension_schema.dart';
import 'package:school_app_flutter/core/database/schema/expense_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/payroll_payments_schema.dart';
import 'package:school_app_flutter/core/database/schema/payroll_schema.dart';
import 'package:school_app_flutter/core/database/schema/staff_attendance_schema.dart';
import 'package:school_app_flutter/core/database/schema/staff_offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/student_photo_schema.dart';
import 'package:school_app_flutter/core/database/schema/ticket_print_jobs_schema.dart';
import 'package:school_app_flutter/core/database/schema/class_timetable_schema.dart';
import 'package:school_app_flutter/core/database/schema/school_calendar_schema.dart';
import 'package:school_app_flutter/core/database/schema/payroll_dashboard_cache_schema.dart';
import 'package:school_app_flutter/core/database/schema/treasury_snapshots_schema.dart';
import 'package:school_app_flutter/core/database/schema/treasury_schema.dart';
import 'package:school_app_flutter/core/database/table_schema.dart';
import 'package:school_app_flutter/core/database/schema/journal_review_schema.dart';

/// Table `outbox` — file d'écriture différée idempotente (socle).
const TableSchema outboxTable = TableSchema(
  name: 'outbox',
  createTableSql: '''
    CREATE TABLE outbox (
      id TEXT PRIMARY KEY,
      aggregate_type TEXT NOT NULL,
      aggregate_id TEXT NOT NULL,
      operation TEXT NOT NULL,
      payload TEXT NOT NULL,
      school_id TEXT,
      status TEXT NOT NULL DEFAULT 'PENDING',
      attempts INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      next_attempt_at INTEGER NOT NULL DEFAULT 0,
      last_error TEXT
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_outbox_status_created ON outbox(status, created_at)',
    'CREATE INDEX idx_outbox_aggregate ON outbox(aggregate_type, aggregate_id)',
  ],
);

/// Table `sync_meta` — curseurs de pull + fraîcheur par ressource (socle).
const TableSchema syncMetaTable = TableSchema(
  name: 'sync_meta',
  createTableSql: '''
    CREATE TABLE sync_meta (
      resource TEXT PRIMARY KEY,
      cursor TEXT,
      synced_at INTEGER
    )
  ''',
);

/// Tables du socle offline (indépendantes des modules métier).
const List<TableSchema> coreOfflineTables = [outboxTable, syncMetaTable];

/// Table `device_meta` — état propre à l'APPAREIL, en clé/valeur
/// (MULTI_ECOLE_PLAN.md, lot 2) : ce que l'éclatement par école a décidé de la
/// base héritée, et au nom de quelle école.
const TableSchema deviceMetaTable = TableSchema(
  name: 'device_meta',
  createTableSql: '''
    CREATE TABLE device_meta (
      key TEXT PRIMARY KEY,
      value TEXT
    )
  ''',
);

/// Tables qui vivent au niveau de l'APPAREIL (`device.db`) et non dans le
/// fichier d'une école. Voir `DeviceDatabase` pour la raison de chacune.
///
/// Une liste d'EXCLUSION, et c'est délibéré : une table de module neuve atterrit
/// d'office dans le fichier de l'école, sans que personne ait à y penser. Seul
/// ce qui appartient réellement au poste a besoin d'être nommé ici.
const Set<String> kDeviceLevelTables = {
  'auth_local_user',
  'auth_local_session',
  'auth_local_membership',
  'account_cache',
  'editique_cache_entries',
};

/// Schéma d'un fichier d'école (`school_<id>.db`) : tout, sauf l'appareil.
///
/// `outbox` et `sync_meta` compris — l'écriture métier et son entrée d'outbox
/// restent ainsi dans UNE transaction, sur UN fichier.
List<TableSchema> buildTenantSchema() => buildOfflineSchema()
    .where((t) => !kDeviceLevelTables.contains(t.name))
    .toList(growable: false);

/// Schéma de `device.db`. `sync_meta` y figure aussi : les curseurs du
/// catalogue éditique vivent avec son index.
List<TableSchema> buildDeviceSchema() => [
  deviceMetaTable,
  syncMetaTable,
  ...buildOfflineSchema().where((t) => kDeviceLevelTables.contains(t.name)),
];

/// Schéma COMPLET — appareil et école réunis, sans `device_meta`.
///
/// C'est le schéma de la base unique d'avant l'éclatement par école : il sert
/// l'escalier de migration hérité (qui monte ce fichier jusqu'à la v48 avant
/// qu'une école l'adopte) et les bases de test mono-fichier. Aucun fichier de
/// production n'est plus créé avec lui.
///
/// Point d'extension additif des branches offline : chaque branche insère la
/// liste de ses tables ici (`...enrollmentFinanceOfflineTables`,
/// `...classroomAttendanceOfflineTables`). C'est le SEUL endroit du socle que
/// les branches éditent pour le schéma — conflit de merge réduit à cette liste.
List<TableSchema> buildOfflineSchema() => [
  ...coreOfflineTables,
  // ── branches offline : ajouter les tables de module ci-dessous ──
  ...authOfflineTables, // session offline (ADR-010 : user/verifier/session/clock)
  ...enrollmentFinanceOfflineTables, // branche A (Inscription + Facturation)
  ...classroomAttendanceOfflineTables, // branche B (Classe + Présence/Discipline)
  ...academicsOfflineTables, // Notes / Cours (academics + schedule, ADR-006)
  ...editiqueOfflineTables, // Éditique — index du cache de restitution (ADR-012)
  ...configurationOfflineTables, // Configuration — brouillon de mise en service
  ...boutiqueOfflineTables, // Boutique — caisse point-de-vente (ADR-020)
  ...expenseOfflineTables, // Dépenses — registre des frais de fonctionnement
  ...staffOfflineTables, // RH — fichier du personnel
  ...staffAttendanceTables, // RH — pointage du personnel
  ...payrollTables, // RH — paie du personnel
  ...payrollPaymentTables, // RH — paiements et arriérés créés à la main (v220)
  ...payrollDashboardCacheTables, // RH — tableau de bord de la paie gardé (v221)
  ...studentPhotoTables, // Photo de l'élève — miroir du flux et geste en attente
  ...courseProgrammeTables, // Cours ▸ Mes cours — le programme (chapitres)
  ...teacherProgrammeTables, // Cours ▸ Mes cours v2 — programmes, leçons, suivi
  ...journalReviewTables, // Cours ▸ Mon journal — visas, remarques, relances
  ...reachedGoalTables, // Cours ▸ Chapitre v2 — objectifs atteints par classe
  ...enrollmentSuspensionTables, // Inscriptions — désactivation d'élèves
  ...classJournalTables, // Cours ▸ Mon journal — le journal de classe
  ...boutiqueDashboardCacheTables, // Boutique — photo hors ligne du tableau de bord
  ...recouvrementDashboardCacheTables, // Recouvrement — photo hors ligne du tableau de bord
  ...enrollmentDashboardCacheTables, // Inscriptions v2 — photo de la vue d'ensemble
  ...enrollmentDossierEventTables, // Inscriptions v2 — journal du dossier
  ...financeV2Tables, // Finances v2 — frais, remboursements, photo du TDB
  ...attendanceJustificationTables, // Présences — justifications des parents
  ...evaluationDepotTables, // Cours — copies déposées par les parents
  ...ticketPrintJobsTables, // Caisse — tickets à imprimer (continuité RC)
  ...coteSaisieTables, // Résultats — saisie des notes (cache et file d'envoi)
  ...enrollmentLevelCorrectionTables, // Inscriptions — correction de niveau
  ...treasuryTables, // Trésorerie — clôtures de caisse (verrou des encaissements)
  ...schoolCalendarTables, // Calendrier scolaire — cadres, calendriers, événements
  ...classTimetableTables, // Emploi du temps par classe — programme, en-têtes, cases
  ...reenrollmentBatchTables, // Inscriptions — réinscription par classe (lot)
  ...studentDocumentTables, // Inscriptions — pièces jointes du dossier
  ...receiptBookTables, // Finances — carnet de reçus (FAC-01, v96)
  ...bulletinsCacheTables, // Résultats — bulletins scellés gardés (v97)
  ...treasurySnapshotsTables, // Trésorerie v2 — dernières réponses datées (v214)
  ...resultsDashboardCacheTables, // Résultats — tableau de bord gardé (v98)
  ...recoveryFollowUpTables, // Recouvrement — marques à renvoyer et promesses (v100)
];
