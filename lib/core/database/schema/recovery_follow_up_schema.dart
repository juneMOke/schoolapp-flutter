import 'package:school_app_flutter/core/database/table_schema.dart';

/// `recovery_marks` — les marques « à renvoyer » (Recouvrement v3, § 2.1).
///
/// Miroir du flux `finance.recovery-marks` : **une ligne par (élève, année)**,
/// d'id uuid5 commun à tous les postes. La ligne porte la question figée
/// (`fee_codes` en JSON, `rule`, seuil), la levée manuelle éventuelle, et
/// `recorded_at`, l'horloge du dernier geste. L'**état** (active, levée…)
/// n'est jamais rangé : il se calcule à la lecture, sur les créances.
///
/// Le geste local en attente vit sur la même ligne (`sync_status` = PENDING) :
/// le flux ne l'écrase pas tant qu'il attend.
const TableSchema recoveryMarksTable = TableSchema(
  name: 'recovery_marks',
  createTableSql: '''
    CREATE TABLE recovery_marks (
      id TEXT PRIMARY KEY,
      school_id TEXT NOT NULL,
      student_id TEXT NOT NULL,
      academic_year_id TEXT NOT NULL,
      fee_codes TEXT,
      rule TEXT,
      threshold_in_cents INTEGER,
      threshold_currency TEXT,
      marked_at TEXT,
      marked_by TEXT,
      lifted_at TEXT,
      lifted_by TEXT,
      lift_reason TEXT,
      recorded_at TEXT NOT NULL,
      server_updated_at TEXT,
      sync_status TEXT NOT NULL DEFAULT 'SYNCED',
      sync_error_code TEXT,
      updated_at INTEGER NOT NULL
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_recovery_marks_year '
        'ON recovery_marks(school_id, academic_year_id)',
    'CREATE INDEX idx_recovery_marks_student '
        'ON recovery_marks(student_id)',
  ],
);

/// `payment_promises` — les promesses de paiement (§ 2.2).
///
/// Miroir du flux `finance.payment-promises`, annulées comprises :
/// l'annulation est tracée, jamais effacée. Id posé par la tablette qui
/// promet ; au plus une promesse vivante par (élève, année) — garde tenue à
/// l'écriture, le serveur annulant la plus ancienne si deux postes
/// promettent hors ligne.
const TableSchema paymentPromisesTable = TableSchema(
  name: 'payment_promises',
  createTableSql: '''
    CREATE TABLE payment_promises (
      id TEXT PRIMARY KEY,
      school_id TEXT NOT NULL,
      student_id TEXT NOT NULL,
      academic_year_id TEXT NOT NULL,
      promised_for TEXT,
      amount_in_cents INTEGER,
      currency TEXT,
      note TEXT,
      recorded_at TEXT NOT NULL,
      recorded_by TEXT,
      cancelled_at TEXT,
      cancelled_by TEXT,
      cancel_reason TEXT,
      server_updated_at TEXT,
      sync_status TEXT NOT NULL DEFAULT 'SYNCED',
      sync_error_code TEXT,
      updated_at INTEGER NOT NULL
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_payment_promises_year '
        'ON payment_promises(school_id, academic_year_id)',
    'CREATE INDEX idx_payment_promises_student '
        'ON payment_promises(student_id)',
  ],
);

const List<TableSchema> recoveryFollowUpTables = [
  recoveryMarksTable,
  paymentPromisesTable,
];
