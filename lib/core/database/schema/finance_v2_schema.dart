import 'package:school_app_flutter/core/database/table_schema.dart';

/// `ref_fee_items` — un **frais** de l'année (contrat Finances v2 §1.1,
/// `feeItems[]` du bundle référentiel) : nom, nature, devise unique. Ses
/// échéances sont les lignes de `ref_fee_tariffs` qui portent son id, une par
/// (niveau, rang). Palier v207.
const TableSchema refFeeItemsTable = TableSchema(
  name: 'ref_fee_items',
  createTableSql: '''
    CREATE TABLE ref_fee_items (
      id TEXT PRIMARY KEY,
      academic_year_id TEXT,
      name TEXT NOT NULL,
      fee_code TEXT NOT NULL,
      currency TEXT NOT NULL,
      sort_order INTEGER NOT NULL DEFAULT 0,
      archived INTEGER NOT NULL DEFAULT 0,
      updated_at INTEGER NOT NULL DEFAULT 0
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_ref_fee_items_year ON ref_fee_items(academic_year_id)',
  ],
);

/// `refund_dues` — un **remboursement à faire** (contrat §1.6, U2) : ce
/// qu'une baisse ou une suppression du barème a laissé de trop-perçu, faute de
/// tranche ouverte dans la même devise. Descend par `/sync/refund-dues` ;
/// jamais écrit par la tablette (le geste « rembourser » viendra plus tard,
/// U7). Palier v207.
const TableSchema refundDuesTable = TableSchema(
  name: 'refund_dues',
  createTableSql: '''
    CREATE TABLE refund_dues (
      id TEXT PRIMARY KEY,
      student_id TEXT NOT NULL,
      academic_year_id TEXT,
      currency TEXT NOT NULL,
      amount_in_cents INTEGER NOT NULL,
      status TEXT NOT NULL,
      revision_id TEXT,
      created_at TEXT,
      updated_at INTEGER NOT NULL DEFAULT 0
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_refund_dues_student ON refund_dues(student_id)',
  ],
);

/// `finance_dashboard_cache` — la dernière photo datée du tableau de bord
/// Finances v2 (contrat §3.1) : une réponse par (école, année, nature).
/// Palier v207.
const TableSchema financeDashboardCacheTable = TableSchema(
  name: 'finance_dashboard_cache',
  createTableSql: '''
    CREATE TABLE finance_dashboard_cache (
      school_id TEXT NOT NULL,
      academic_year_id TEXT NOT NULL,
      kind TEXT NOT NULL,
      payload TEXT NOT NULL,
      fetched_at INTEGER NOT NULL,
      PRIMARY KEY (school_id, academic_year_id, kind)
    )
  ''',
);

const List<TableSchema> financeV2Tables = [
  refFeeItemsTable,
  refundDuesTable,
  financeDashboardCacheTable,
];
