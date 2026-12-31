import 'package:school_app_flutter/core/database/table_schema.dart';

/// `payroll_dashboard_cache` (v220) — la dernière réponse du serveur au
/// tableau de bord de la paie, par question (compte, mois, filtre).
///
/// Une lecture gardée, jamais un miroir : rien n'y descend par le pull, rien
/// n'en part. Hors ligne, la page s'affiche sur elle, datée. Bornée : les
/// questions les plus anciennes sont oubliées.
///
/// - `payload` : le JSON reçu, tel quel.
/// - `fetched_at` : epoch ms de la réponse.
const TableSchema payrollDashboardCacheTable = TableSchema(
  name: 'payroll_dashboard_cache',
  createTableSql: '''
    CREATE TABLE payroll_dashboard_cache (
      school_id TEXT NOT NULL,
      question_key TEXT NOT NULL,
      payload TEXT NOT NULL,
      fetched_at INTEGER NOT NULL,
      PRIMARY KEY (school_id, question_key)
    )
  ''',
);

const List<TableSchema> payrollDashboardCacheTables = [
  payrollDashboardCacheTable,
];
