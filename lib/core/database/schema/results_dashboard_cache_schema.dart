import 'package:school_app_flutter/core/database/table_schema.dart';

/// `results_dashboard_cache` — la dernière réponse du serveur au tableau de
/// bord Résultats, **par question** (année, cible, périmètre), avec son `ETag`.
///
/// Une **lecture gardée**, pas un miroir : rien n'y descend par le pull, rien
/// ne s'y écrit par l'outbox. À la réouverture, `If-None-Match` ⇒ `304` : la
/// copie est reprise sans rien télécharger. Hors ligne, la page s'affiche sur
/// elle, datée. Le fichier de base est celui de l'école : une autre école ne
/// la voit jamais. Bornée (les plus anciennes questions sont oubliées).
///
/// - `question_key` : la question encodée (`cibleKey|scope|scopeId`).
/// - `payload` : le JSON reçu, tel quel.
/// - `fetched_at` : epoch ms de la réponse.
const TableSchema resultsDashboardCacheTable = TableSchema(
  name: 'results_dashboard_cache',
  createTableSql: '''
    CREATE TABLE results_dashboard_cache (
      academic_year_id TEXT NOT NULL,
      question_key TEXT NOT NULL,
      etag TEXT,
      payload TEXT NOT NULL,
      fetched_at INTEGER NOT NULL,
      PRIMARY KEY (academic_year_id, question_key)
    )
  ''',
);

const List<TableSchema> resultsDashboardCacheTables = [
  resultsDashboardCacheTable,
];
