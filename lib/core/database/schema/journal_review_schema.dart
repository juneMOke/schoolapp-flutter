import 'package:school_app_flutter/core/database/table_schema.dart';

/// `journal_suivi` — ce que la direction dit du journal d'un enseignant :
/// visas, remarques, relances, et ses propres réponses (v225).
///
/// - Partition par compte (`owner_uid`) : deux enseignants d'une tablette.
/// - `type` : `VISA`, `REMARQUE`, `REPONSE` ou `RELANCE`. Un visa retiré
///   reste, `actif` à 0.
/// - `jour` : le jour visé ou commenté ; pour une relance, celui de l'envoi,
///   et `semaine` est le lundi rappelé.
/// - `parent_id` : la remarque à laquelle répond une réponse.
/// - `lu_le` : posé ici à l'ouverture, avant que le serveur ne le sache.
/// - `sync_status` ne sert qu'aux réponses, écrites ici.
const TableSchema journalSuiviTable = TableSchema(
  name: 'journal_suivi',
  createTableSql: '''
    CREATE TABLE journal_suivi (
      id TEXT NOT NULL,
      owner_uid TEXT NOT NULL DEFAULT '',
      type TEXT NOT NULL,
      jour TEXT NOT NULL,
      semaine TEXT,
      cours_id TEXT,
      time_slot_id TEXT,
      parent_id TEXT,
      texte TEXT,
      seances_json TEXT,
      actif INTEGER NOT NULL DEFAULT 1,
      auteur TEXT,
      fait_le TEXT NOT NULL,
      lu_le TEXT,
      server_updated_at TEXT,
      sync_status TEXT NOT NULL DEFAULT 'SYNCED',
      updated_at INTEGER NOT NULL,
      PRIMARY KEY (id, owner_uid)
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_journal_suivi_jour ON journal_suivi(owner_uid, jour)',
  ],
);

const List<TableSchema> journalReviewTables = [journalSuiviTable];
