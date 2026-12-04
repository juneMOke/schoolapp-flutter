import 'package:school_app_flutter/core/database/table_schema.dart';

/// `receipt_ranges` — les plages du carnet de reçus réservées par cette
/// tablette (audit FAC-01, contrat S1 §2, palier v96).
///
/// `next_number` : le prochain numéro à servir ; la plage est épuisée quand il
/// dépasse `last_number`. Il ne fait que monter, dans la MÊME transaction que
/// l'écriture du versement qui prend le numéro : un numéro n'est jamais servi
/// deux fois, et jamais perdu par un encaissement qui échoue.
///
/// `closed_at` : plage close (rendue, fin d'année, révocation) — plus aucun
/// numéro n'en sort.
const TableSchema receiptRangesTable = TableSchema(
  name: 'receipt_ranges',
  createTableSql: '''
    CREATE TABLE receipt_ranges (
      range_id TEXT PRIMARY KEY,
      request_id TEXT NOT NULL,
      device_id TEXT NOT NULL,
      academic_year_id TEXT NOT NULL,
      prefix TEXT NOT NULL,
      first_number INTEGER NOT NULL,
      last_number INTEGER NOT NULL,
      next_number INTEGER NOT NULL,
      reserved_at TEXT,
      closed_at TEXT
    )
  ''',
);

/// `receipt_range_requests` — une réservation partie et pas encore revenue.
/// Son `id` est écrit AVANT l'appel : une réponse perdue se rejoue sous le
/// même id, et le serveur rend la même plage au lieu d'en réserver une autre.
const TableSchema receiptRangeRequestsTable = TableSchema(
  name: 'receipt_range_requests',
  createTableSql: '''
    CREATE TABLE receipt_range_requests (
      id TEXT PRIMARY KEY,
      device_id TEXT NOT NULL,
      academic_year_id TEXT NOT NULL,
      created_at INTEGER NOT NULL
    )
  ''',
);

const List<TableSchema> receiptBookTables = [
  receiptRangesTable,
  receiptRangeRequestsTable,
];
