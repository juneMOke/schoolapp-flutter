import 'package:school_app_flutter/core/database/table_schema.dart';

/// `enrollment_dossier_events` — le journal du dossier d'un élève (Dossier
/// v2, contrat §2.2), miroir du flux `enrollment.dossier-events`.
///
/// En ajout seul côté serveur : une ligne ne se modifie ni ne s'efface. La
/// tablette ne fait que la recopier (REPLACE sur `id`, rejeu sans effet).
///
/// - `kind` : `CONFIRMED`, `EDITED` ou `CLASS_CHANGED` ;
/// - `sections` / `missing` : tableaux JSON de codes (`IDENTITY`…,
///   `FIRST_NAME`…), `[]` quand vides ;
/// - `occurred_at` : l'instant de la saisie (ISO-8601), borné par le serveur ;
/// - `author_id` / `author_name` : le compte, nom déjà formé par le serveur
///   (§2.8), nuls quand inconnu.
const TableSchema enrollmentDossierEventsTable = TableSchema(
  name: 'enrollment_dossier_events',
  createTableSql: '''
    CREATE TABLE enrollment_dossier_events (
      id TEXT PRIMARY KEY,
      enrollment_id TEXT NOT NULL,
      student_id TEXT NOT NULL,
      academic_year_id TEXT NOT NULL,
      kind TEXT NOT NULL,
      sections TEXT NOT NULL DEFAULT '[]',
      missing TEXT NOT NULL DEFAULT '[]',
      occurred_at TEXT NOT NULL,
      author_id TEXT,
      author_name TEXT,
      server_updated_at TEXT
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_enrollment_dossier_events_enrollment '
        'ON enrollment_dossier_events(enrollment_id)',
  ],
);

const List<TableSchema> enrollmentDossierEventTables = [
  enrollmentDossierEventsTable,
];
