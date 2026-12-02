import 'package:school_app_flutter/core/database/table_schema.dart';

/// `reenrollment_batch_lines` — les lignes d'une réinscription par classe
/// (R23, palier v92), en attente d'envoi puis tranchées par le serveur.
///
/// Superposées à la liste Réinscriptions tant que le dossier n'est pas
/// redescendu par `/sync/enrollments`. `enrollment_id` est l'uuid5 convenu
/// avec le serveur : une ligne rejouée garde son id.
const TableSchema reenrollmentBatchLinesTable = TableSchema(
  name: 'reenrollment_batch_lines',
  createTableSql: '''
    CREATE TABLE reenrollment_batch_lines (
      enrollment_id TEXT PRIMARY KEY,
      batch_id TEXT NOT NULL,
      school_id TEXT,
      student_id TEXT NOT NULL,
      academic_year_id TEXT NOT NULL,
      school_level_group_id TEXT NOT NULL,
      school_level_id TEXT NOT NULL,
      enrollment_date TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'PENDING',
      code TEXT,
      existing_enrollment_id TEXT,
      created_at INTEGER NOT NULL DEFAULT 0
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_reenrollment_batch_lines_batch '
        'ON reenrollment_batch_lines(batch_id)',
    'CREATE INDEX idx_reenrollment_batch_lines_student '
        'ON reenrollment_batch_lines(student_id)',
  ],
);

/// `enrollment_outcome_gestures` — l'issue N-1 posée à la main (ajourné,
/// levée), en attente d'envoi (R24, palier v92). Superposée à la cohorte
/// tant que le serveur ne l'a pas tranchée ; la dernière saisie gagne
/// (`recorded_at`, comme au serveur).
const TableSchema enrollmentOutcomeGesturesTable = TableSchema(
  name: 'enrollment_outcome_gestures',
  createTableSql: '''
    CREATE TABLE enrollment_outcome_gestures (
      previous_enrollment_id TEXT PRIMARY KEY,
      student_id TEXT NOT NULL,
      school_id TEXT,
      outcome TEXT NOT NULL,
      recorded_at TEXT NOT NULL
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_enrollment_outcome_gestures_student '
        'ON enrollment_outcome_gestures(student_id)',
  ],
);

const List<TableSchema> reenrollmentBatchTables = [
  reenrollmentBatchLinesTable,
  enrollmentOutcomeGesturesTable,
];
