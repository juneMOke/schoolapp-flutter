import 'package:school_app_flutter/core/database/table_schema.dart';

/// `treasury_snapshots` (v214) — les dernières réponses du serveur aux écrans
/// de la trésorerie, montrées **datées** quand le réseau manque.
///
/// La tablette ne sait calculer aucun solde : elle ne reçoit pas les
/// mouvements des autres postes. Hors ligne, elle montre donc ce que le
/// serveur a dit en dernier, jamais un montant recomposé. Rien n'y descend
/// par le pull, rien n'en part : la perdre ne coûte qu'un écran d'erreur.
///
/// - `kind` : `overview`, `day` (la journée en cours seulement), `registers`,
///   ou `evolution:<période>` (jamais une plage libre).
/// - `payload` : le JSON reçu, tel quel.
/// - `fetched_at` : epoch ms de la réponse.
const TableSchema treasurySnapshotsTable = TableSchema(
  name: 'treasury_snapshots',
  createTableSql: '''
    CREATE TABLE treasury_snapshots (
      school_id TEXT NOT NULL,
      kind TEXT NOT NULL,
      payload TEXT NOT NULL,
      fetched_at INTEGER NOT NULL,
      PRIMARY KEY (school_id, kind)
    )
  ''',
);

const List<TableSchema> treasurySnapshotsTables = [treasurySnapshotsTable];
