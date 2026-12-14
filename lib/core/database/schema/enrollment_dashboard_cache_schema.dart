import 'package:school_app_flutter/core/database/table_schema.dart';

/// `enrollment_dashboard_cache` — la dernière vue d'ensemble du tableau de
/// bord v2 des inscriptions reçue du serveur (contrat §2, Q3).
///
/// Ce n'est **pas** un miroir : rien ne s'y écrit par l'outbox, rien n'y
/// descend par le pull. Hors ligne, l'écran montre ces chiffres, datés par
/// `situationAt` ; la perdre ne coûte qu'un écran d'erreur réseau. Le rythme
/// d'une période, la réinscription et la liste demandent le réseau.
///
/// - `payload` : le JSON reçu, tel quel.
/// - `fetched_at` : epoch ms de la réception.
const TableSchema enrollmentDashboardCacheTable = TableSchema(
  name: 'enrollment_dashboard_cache',
  createTableSql: '''
    CREATE TABLE enrollment_dashboard_cache (
      school_id TEXT NOT NULL,
      academic_year_id TEXT NOT NULL,
      payload TEXT NOT NULL,
      fetched_at INTEGER NOT NULL,
      PRIMARY KEY (school_id, academic_year_id)
    )
  ''',
);

const List<TableSchema> enrollmentDashboardCacheTables = [
  enrollmentDashboardCacheTable,
];
