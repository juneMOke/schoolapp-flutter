import 'package:school_app_flutter/core/database/table_schema.dart';

/// `student_documents` — les pièces jointes du dossier d'un élève (R10,
/// palier v93) : acte de naissance, bulletins, autres. Métadonnées seules :
/// les octets vivent chiffrés dans le magasin du module, sous l'`id` de la
/// pièce.
///
/// `school_level_id`, `level_key`, `level_name` : la classe d'un bulletin
/// (pièces jointes v2, palier v95), nulle pour les autres pièces.
///
/// `created_by_id` / `created_by_name` (palier v203) : le compte qui a déposé
/// la pièce (`StudentDocumentDelta.createdBy`), nuls pour une pièce locale.
///
/// `sync_status` : `PENDING_SYNC` (en attente d'envoi), `SYNCED`,
/// `SYNC_ERROR` (refusée, avec son code), `DELETE_PENDING` (retrait en
/// attente d'envoi : la ligne ne se montre plus).
const TableSchema studentDocumentsTable = TableSchema(
  name: 'student_documents',
  createTableSql: '''
    CREATE TABLE student_documents (
      id TEXT PRIMARY KEY,
      school_id TEXT,
      student_id TEXT NOT NULL,
      academic_year_id TEXT,
      kind TEXT NOT NULL,
      school_level_id TEXT,
      level_key TEXT,
      level_name TEXT,
      file_name TEXT,
      mime_type TEXT NOT NULL,
      size_bytes INTEGER NOT NULL,
      sha256 TEXT,
      captured_at TEXT NOT NULL,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC',
      sync_error TEXT,
      sync_error_code TEXT,
      updated_at INTEGER NOT NULL DEFAULT 0,
      created_by_id TEXT,
      created_by_name TEXT
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_student_documents_student '
        'ON student_documents(student_id, kind)',
  ],
);

const List<TableSchema> studentDocumentTables = [studentDocumentsTable];
