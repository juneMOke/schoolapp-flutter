import 'package:school_app_flutter/core/database/table_schema.dart';

/// Classes v2 (v217) : les gestes de répartition et l'historique d'un niveau.
///
/// Un mouvement est un lot : une répartition de 44 élèves, un transfert, une
/// annulation. Ses effets se lisent ailleurs, là où tous les modules les
/// lisent déjà : une ligne `classroom_transfers` pour un changement de classe,
/// une ligne provisoire de `ref_classroom_members` pour un premier placement.
/// Les deux portent `movement_id` tant que le serveur n'a pas répondu.

/// `sent_at` est posé avant le premier envoi : un geste jamais parti s'efface
/// sans passer par le serveur (contrat F4), un geste parti s'annule par un
/// mouvement `UNDO`.
const TableSchema classroomMovementsTable = TableSchema(
  name: 'classroom_movements',
  createTableSql: '''
    CREATE TABLE classroom_movements (
      id TEXT PRIMARY KEY,
      academic_year_id TEXT NOT NULL,
      school_level_id TEXT NOT NULL,
      kind TEXT NOT NULL,
      reverts_id TEXT,
      moved_at INTEGER NOT NULL,
      author_id TEXT,
      author_name TEXT,
      author_role TEXT,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC',
      sync_error TEXT,
      sent_at INTEGER,
      server_updated_at INTEGER,
      synced_at INTEGER
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_classroom_movements_level '
        'ON classroom_movements(academic_year_id, school_level_id, moved_at)',
    'CREATE INDEX idx_classroom_movements_reverts '
        'ON classroom_movements(reverts_id)',
  ],
);

/// Un élève du lot. `outcome` : `APPLIED`, la raison d'une ligne passée, ou nul
/// tant que rien n'est connu. `snapshot` garde la ligne membre retirée par
/// l'annulation d'un placement, rendue si le serveur refuse.
const TableSchema classroomMovementLinesTable = TableSchema(
  name: 'classroom_movement_lines',
  createTableSql: '''
    CREATE TABLE classroom_movement_lines (
      movement_id TEXT NOT NULL,
      student_id TEXT NOT NULL,
      from_classroom_id TEXT,
      to_classroom_id TEXT,
      outcome TEXT,
      snapshot TEXT,
      PRIMARY KEY (movement_id, student_id)
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_classroom_movement_lines_student '
        'ON classroom_movement_lines(student_id)',
  ],
);

/// Les classes d'une année passée, telles que le serveur les a rendues : à
/// part, pour ne jamais mêler deux années dans `ref_classrooms`.
const TableSchema classroomYearSnapshotsTable = TableSchema(
  name: 'classroom_year_snapshots',
  createTableSql: '''
    CREATE TABLE classroom_year_snapshots (
      academic_year_id TEXT PRIMARY KEY,
      payload TEXT NOT NULL,
      fetched_at INTEGER NOT NULL
    )
  ''',
);

const List<TableSchema> classroomMovementTables = [
  classroomMovementsTable,
  classroomMovementLinesTable,
  classroomYearSnapshotsTable,
];
