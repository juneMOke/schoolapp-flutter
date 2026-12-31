import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/payroll_payments_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v219 — les paiements de la Paie v2, depuis une base v218 remplie.
void main() {
  sqfliteFfiInit();

  Future<Database> openDb() async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    addTearDown(db.close);
    return db;
  }

  Future<Database> openFresh() async {
    final db = await openDb();
    for (final table in buildTenantSchema()) {
      await db.execute(table.createTableSql);
      for (final sql in table.createIndexSql) {
        await db.execute(sql);
      }
    }
    return db;
  }

  Future<List<(Object?, Object?)>> columnsOf(Database db, String table) async =>
      [
        for (final row in await db.rawQuery('PRAGMA table_info($table)'))
          (row['name'], row['type']),
      ];

  const altered = {
    'payroll_disbursements': ['payment_id', 'after_closing', 'push_entry_id'],
    'ref_payroll_settings': ['payments', 'settings_version'],
  };

  /// La base telle que la v218 l'a laissée : le schéma d'aujourd'hui sans ce
  /// que ce palier ajoute, et des données dans les deux tables touchées.
  Future<Database> openV218() async {
    final db = await openFresh();
    for (final table in payrollPaymentTables) {
      await db.execute('DROP TABLE ${table.name}');
    }
    await db.execute('DROP INDEX idx_payroll_disbursements_payment');
    for (final entry in altered.entries) {
      for (final column in entry.value) {
        await db.execute('ALTER TABLE ${entry.key} DROP COLUMN $column');
      }
    }
    for (final (id, status) in [('d-1', 'SYNCED'), ('d-2', 'SYNC_ERROR')]) {
      await db.insert('payroll_disbursements', {
        'id': id,
        'school_id': 's-1',
        'month': '2026-08',
        'staff_member_id': 'm-1',
        'validation_gesture_id': 'g-1',
        'amount_in_cents': 12345,
        'currency': 'USD',
        'mode': 'CASH',
        'signed_register': 1,
        'paid_at': '2026-09-01T09:00:00Z',
        'sync_status': status,
        'batch_id': 'lot-1',
      });
    }
    await db.insert('ref_payroll_settings', {
      'school_id': 's-1',
      'monthly_hours_divisor': 180,
      'overtime_multiplier_permille': 1300,
      'allowance_eligible_kinds': '[]',
      'by_currency': '[]',
    });
    await db.insert('outbox', {
      'id': 'PAYROLL_DISBURSEMENT:d-3',
      'aggregate_type': 'PAYROLL_DISBURSEMENT',
      'aggregate_id': 'payroll-line:2026-08:m-1',
      'operation': 'upsert',
      'payload': '{"authorId":"u-1"}',
      'school_id': 's-1',
      'created_at': 1,
    });
    for (final resource in [
      'payroll_disbursements@s-1',
      'payrolls@s-1',
      'enrollment_referential',
    ]) {
      await db.insert('sync_meta', {'resource': resource, 'cursor': 'c'});
    }
    return db;
  }

  test('le palier courant est au moins 219', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(219));
  });

  test('une base v218 remplie rejoint une base neuve ; rejouable', () async {
    final migrated = await openV218();
    await migrateTenantDatabase(migrated, 218);
    await migrateTenantDatabase(migrated, 218);

    final fresh = await openFresh();
    for (final table in [
      for (final table in payrollPaymentTables) table.name,
      ...altered.keys,
    ]) {
      expect(
        await columnsOf(migrated, table),
        await columnsOf(fresh, table),
        reason: table,
      );
      expect(await columnsOf(migrated, table), isNotEmpty, reason: table);
    }
    Future<Set<Object?>> indexes(Database db) async => {
      for (final row in await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index' "
        "AND name LIKE 'idx_payroll%'",
      ))
        row['name'],
    };
    expect(await indexes(migrated), await indexes(fresh));
  });

  test(
    'aucun versement, aucun réglage, aucun envoi en file ne se perd',
    () async {
      final db = await openV218();
      await migrateTenantDatabase(db, 218);

      final rows = await db.query('payroll_disbursements', orderBy: 'id');
      expect(rows, hasLength(2));
      expect(rows.first['amount_in_cents'], 12345);
      expect(rows.first['batch_id'], 'lot-1');
      expect(rows.first['payment_id'], isNull);
      expect(rows.first['after_closing'], 0);
      // Un versement « à régulariser » le reste.
      expect(rows.last['sync_status'], 'SYNC_ERROR');

      final settings = (await db.query('ref_payroll_settings')).single;
      expect(settings['monthly_hours_divisor'], 180);
      expect(settings['payments'], isNull);
      expect(await db.query('outbox'), hasLength(1));
    },
  );

  test('versements et référentiel se re-tirent, les autres flux non', () async {
    final db = await openV218();
    await migrateTenantDatabase(db, 218);
    expect(
      [for (final row in await db.query('sync_meta')) row['resource']],
      ['payrolls@s-1'],
    );
  });
}
