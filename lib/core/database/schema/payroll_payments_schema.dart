/// Tables des paiements et des arriérés créés à la main (Paie v2, palier
/// v220, contrat `PAIE_V2_CONTRAT_BACK.md`).
///
/// `status` y porte toujours l'état **du serveur**. Ce que la tablette a fait
/// depuis vit dans `payroll_payment_gestures`, et l'emporte à la lecture
/// seulement (`PayrollPaymentState`). Un refus n'a donc rien à défaire.
library;

import 'package:school_app_flutter/core/database/table_schema.dart';

/// `payroll_payments` — un paiement : ce que l'école décide de verser.
///
/// - `reference` : `NULL` tant que le serveur ne l'a pas numéroté ;
/// - `server_payload` : la dernière version descendue (JSON). Un brouillon
///   refusé parce que l'état a changé ailleurs s'y relit, sans attendre le
///   réseau ;
/// - `client_updated_at` : l'horloge du contenu, dernier écrit gagnant.
const TableSchema payrollPaymentsTable = TableSchema(
  name: 'payroll_payments',
  createTableSql: '''
    CREATE TABLE payroll_payments (
      id TEXT PRIMARY KEY,
      school_id TEXT NOT NULL,
      reference TEXT,
      kind TEXT NOT NULL,
      circuit TEXT NOT NULL DEFAULT 'VALIDATION',
      status TEXT NOT NULL DEFAULT 'DRAFT',
      review_status TEXT,
      month TEXT,
      currency TEXT NOT NULL,
      tranche_rank INTEGER,
      share_percent INTEGER NOT NULL,
      rounding_step_in_cents INTEGER NOT NULL,
      self_approved INTEGER NOT NULL DEFAULT 0,
      rejection_reason TEXT,
      close_reason TEXT,
      flag TEXT,
      declaration TEXT,
      client_updated_at TEXT NOT NULL,
      server_updated_at TEXT,
      server_payload TEXT,
      deleted_at TEXT,
      sync_status TEXT NOT NULL DEFAULT 'SYNCED',
      sync_error TEXT,
      sync_error_code TEXT,
      created_at INTEGER NOT NULL DEFAULT 0,
      updated_at INTEGER NOT NULL DEFAULT 0
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_payroll_payments_month '
        'ON payroll_payments(school_id, month)',
  ],
);

/// `payroll_payment_lines` — un agent d'un paiement.
const TableSchema payrollPaymentLinesTable = TableSchema(
  name: 'payroll_payment_lines',
  createTableSql: '''
    CREATE TABLE payroll_payment_lines (
      payment_id TEXT NOT NULL,
      staff_member_id TEXT NOT NULL,
      adjusted INTEGER NOT NULL DEFAULT 0,
      planned_mode TEXT,
      position INTEGER NOT NULL DEFAULT 0,
      PRIMARY KEY (payment_id, staff_member_id)
    )
  ''',
);

/// `payroll_payment_items` — ce qu'une ligne verse, par origine. `item_key` :
/// le mois de paie, ou l'arriéré créé à la main. `paid_in_cents` et
/// `remaining_in_cents` sont ceux du serveur.
const TableSchema payrollPaymentItemsTable = TableSchema(
  name: 'payroll_payment_items',
  createTableSql: '''
    CREATE TABLE payroll_payment_items (
      payment_id TEXT NOT NULL,
      staff_member_id TEXT NOT NULL,
      source TEXT NOT NULL,
      item_key TEXT NOT NULL,
      due_in_cents INTEGER NOT NULL,
      amount_in_cents INTEGER NOT NULL,
      paid_in_cents INTEGER NOT NULL DEFAULT 0,
      remaining_in_cents INTEGER,
      position INTEGER NOT NULL DEFAULT 0,
      PRIMARY KEY (payment_id, staff_member_id, source, item_key)
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_payroll_payment_items_key '
        'ON payroll_payment_items(item_key)',
  ],
);

/// `payroll_payment_gestures` — le fil des gestes d'un paiement
/// (`owner_kind = 'PAYMENT'`) ou d'un arriéré créé à la main
/// (`'MANUAL_ARREAR'`), un par ligne, jamais fusionnés. `id` = le `gestureId`.
///
/// - `needs_receipt` : l'état ne bouge qu'à l'accusé du serveur ;
/// - `refusal_details` : ce que le serveur joint à un refus (JSON).
const TableSchema payrollPaymentGesturesTable = TableSchema(
  name: 'payroll_payment_gestures',
  createTableSql: '''
    CREATE TABLE payroll_payment_gestures (
      id TEXT PRIMARY KEY,
      school_id TEXT NOT NULL,
      owner_kind TEXT NOT NULL,
      owner_id TEXT NOT NULL,
      kind TEXT NOT NULL,
      reason TEXT,
      flag_reason_code TEXT,
      recorded_at TEXT NOT NULL,
      author_id TEXT,
      author_name TEXT,
      needs_receipt INTEGER NOT NULL DEFAULT 0,
      refusal_details TEXT,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC',
      sync_error TEXT,
      sync_error_code TEXT,
      created_at INTEGER NOT NULL DEFAULT 0
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_payroll_payment_gestures_owner '
        'ON payroll_payment_gestures(owner_kind, owner_id)',
  ],
);

/// `payroll_payment_proofs` — les preuves d'accord, métadonnées seules : les
/// octets sont dans le magasin chiffré. Même `owner_kind` que les gestes.
const TableSchema payrollPaymentProofsTable = TableSchema(
  name: 'payroll_payment_proofs',
  createTableSql: '''
    CREATE TABLE payroll_payment_proofs (
      id TEXT PRIMARY KEY,
      school_id TEXT NOT NULL,
      owner_kind TEXT NOT NULL,
      owner_id TEXT NOT NULL,
      file_name TEXT,
      content_type TEXT NOT NULL,
      size_bytes INTEGER NOT NULL DEFAULT 0,
      added_at TEXT,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC',
      sync_error TEXT,
      sync_error_code TEXT,
      created_at INTEGER NOT NULL DEFAULT 0
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_payroll_payment_proofs_owner '
        'ON payroll_payment_proofs(owner_kind, owner_id)',
  ],
);

/// `payroll_manual_arrears` — une dette créée à la main. `status` vide : le
/// serveur ne la connaît pas encore. `staff_member_ids` : liste JSON.
const TableSchema payrollManualArrearsTable = TableSchema(
  name: 'payroll_manual_arrears',
  createTableSql: '''
    CREATE TABLE payroll_manual_arrears (
      id TEXT PRIMARY KEY,
      school_id TEXT NOT NULL,
      reference TEXT,
      nature TEXT NOT NULL,
      origin_month TEXT NOT NULL,
      currency TEXT NOT NULL,
      amount_per_staff_in_cents INTEGER NOT NULL,
      staff_member_ids TEXT NOT NULL,
      reason TEXT,
      status TEXT,
      circuit TEXT NOT NULL DEFAULT 'VALIDATION',
      review_status TEXT,
      self_approved INTEGER NOT NULL DEFAULT 0,
      rejection_reason TEXT,
      flag TEXT,
      declaration TEXT,
      client_updated_at TEXT NOT NULL,
      server_updated_at TEXT,
      deleted_at TEXT,
      sync_status TEXT NOT NULL DEFAULT 'SYNCED',
      sync_error TEXT,
      sync_error_code TEXT,
      created_at INTEGER NOT NULL DEFAULT 0,
      updated_at INTEGER NOT NULL DEFAULT 0
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_payroll_manual_arrears_school '
        'ON payroll_manual_arrears(school_id, origin_month)',
  ],
);

/// `payroll_manual_arrear_disbursements` — l'argent remis sur un arriéré créé
/// à la main. À part des versements de salaire : la tablette v1 ne les connaît
/// pas. Un versement refusé n'est **jamais effacé**.
const TableSchema payrollManualArrearDisbursementsTable = TableSchema(
  name: 'payroll_manual_arrear_disbursements',
  createTableSql: '''
    CREATE TABLE payroll_manual_arrear_disbursements (
      id TEXT PRIMARY KEY,
      school_id TEXT NOT NULL,
      arrear_id TEXT NOT NULL,
      staff_member_id TEXT NOT NULL,
      amount_in_cents INTEGER NOT NULL,
      currency TEXT NOT NULL,
      mode TEXT NOT NULL,
      operator TEXT,
      payout_phone TEXT,
      reference TEXT,
      bank_name TEXT,
      bank_account TEXT,
      signed_register INTEGER NOT NULL DEFAULT 0,
      batch_id TEXT,
      payment_id TEXT,
      after_closing INTEGER NOT NULL DEFAULT 0,
      push_entry_id TEXT,
      paid_at TEXT NOT NULL,
      author_name TEXT,
      cancelled_at TEXT,
      cancellation_id TEXT,
      cancellation_reason TEXT,
      cancellation_status TEXT,
      cancellation_error TEXT,
      server_updated_at TEXT,
      sync_status TEXT NOT NULL DEFAULT 'SYNCED',
      sync_error TEXT,
      sync_error_code TEXT,
      created_at INTEGER NOT NULL DEFAULT 0
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_payroll_manual_disbursements_arrear '
        'ON payroll_manual_arrear_disbursements(arrear_id)',
    'CREATE INDEX idx_payroll_manual_disbursements_cancellation '
        'ON payroll_manual_arrear_disbursements(cancellation_id)',
  ],
);

const List<TableSchema> payrollPaymentTables = [
  payrollPaymentsTable,
  payrollPaymentLinesTable,
  payrollPaymentItemsTable,
  payrollPaymentGesturesTable,
  payrollPaymentProofsTable,
  payrollManualArrearsTable,
  payrollManualArrearDisbursementsTable,
];
