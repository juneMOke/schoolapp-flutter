import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v211 — Dépenses v2 : familles, dépôt, bon de sortie, pièces, photo
/// du tableau de bord ; v212 — les dépenses récurrentes ; dépenses et référentiel se re-tirent en entier.
const _added = <String, List<String>>{
  'ref_expense_types': [
    'family_code',
    'family_label',
    'family_short_label',
    'family_accounts',
    'family_sort_order',
  ],
  'expenses': [
    'submitted_at',
    'disbursement_slip_number',
    'insufficient_funds_reason',
    'self_approved',
    'attachments',
    // v212 : la récurrence.
    'recurrence_id',
    'recurrence_due_date',
    'recurrence_frequency',
    'recurrence_next_due_date',
    'recurrence_stopped_at',
    'recurrence_wanted',
    'recurrence_skips_pending',
    'recurrence_stop_pending',
  ],
};

void main() {
  sqfliteFfiInit();

  Future<Database> open() => databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(singleInstance: false),
  );
  Future<List<String>> columnsOf(Database on, String table) async => [
    for (final row in await on.rawQuery('PRAGMA table_info($table)'))
      row['name'] as String,
  ];
  String createSql(String table) =>
      buildOfflineSchema().firstWhere((t) => t.name == table).createTableSql;

  Future<Database> v210Base() async {
    final db = await open();
    for (final MapEntry(:key, :value) in _added.entries) {
      var sql = createSql(key);
      for (final column in value) {
        sql = sql.replaceFirst(RegExp('\\n\\s*$column [^,\\n]*,?'), '');
      }
      // La dernière colonne gardée ne finit plus par une virgule.
      sql = sql
          .replaceAll(RegExp(r'--[^\n]*'), '')
          .replaceFirst(RegExp(r',\s*\)\s*$'), ')');
      await db.execute(sql);
    }
    await db.execute(createSql('sync_meta'));
    return db;
  }

  test('le palier courant est au moins 211', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(211));
  });

  test('montée rejouable, mêmes colonnes et même ordre qu’à neuf', () async {
    final db = await v210Base();
    addTearDown(db.close);
    expect(await columnsOf(db, 'expenses'), isNot(contains('submitted_at')));

    await migrateTenantDatabase(db, 210);
    await migrateTenantDatabase(db, 210);

    final fresh = await open();
    addTearDown(fresh.close);
    for (final table in _added.keys) {
      await fresh.execute(createSql(table));
      expect(await columnsOf(db, table), await columnsOf(fresh, table));
    }
    expect(await columnsOf(db, 'expense_overview_cache'), isNotEmpty);
  });

  test('dépenses et référentiel oublient leur curseur, eux seuls', () async {
    final db = await v210Base();
    addTearDown(db.close);
    for (final resource in const [
      'expenses@s1',
      'expenses_rh_visibility@s1',
      'enrollment_referential',
      'finance_payments',
    ]) {
      await db.insert('sync_meta', {
        'resource': resource,
        'cursor': 'c',
        'synced_at': 1,
      });
    }
    await migrateTenantDatabase(db, 210);
    expect([
      for (final r in await db.query('sync_meta')) r['resource'],
    ], unorderedEquals(['expenses_rh_visibility@s1', 'finance_payments']));
  });
}
