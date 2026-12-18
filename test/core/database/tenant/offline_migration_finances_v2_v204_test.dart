import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v204 — Finances v2 : frais et rangs, révision, remboursements,
/// mobile money, lien du payeur, rendu, arrondi, photo du tableau de bord.
Future<Database> _openDb() => databaseFactoryFfi.openDatabase(
  inMemoryDatabasePath,
  options: OpenDatabaseOptions(singleInstance: false),
);

const _added = <String, List<String>>{
  'ref_fee_tariffs': [
    'fee_item_id',
    'installment_rank',
    'installment_count',
    'archived',
  ],
  'student_charges': [
    'fee_item_id',
    'installment_rank',
    'installment_count',
    'revised_at',
  ],
  'payments': [
    'external_reference',
    'mobile_money_operator',
    'payer_relationship',
    'change_given',
  ],
  'payment_allocations': ['revision_id', 'refund_due_id'],
  // `rate_text` (v205) est retiré aussi : la base de départ est celle d'avant
  // le v204, et la montée la rejoue jusqu'au palier courant.
  'payment_tenders': ['rounding_in_cents', 'rate_text'],
};

void main() {
  sqfliteFfiInit();

  Future<List<String>> columnsOf(Database on, String table) async => [
    for (final row in await on.rawQuery('PRAGMA table_info($table)'))
      row['name'] as String,
  ];

  String createSql(String table) =>
      buildOfflineSchema().firstWhere((t) => t.name == table).createTableSql;

  /// Les cinq tables telles qu'au palier 203 : sans les colonnes du v204.
  Future<Database> v203Base() async {
    final db = await _openDb();
    for (final entry in _added.entries) {
      var sql = createSql(entry.key);
      for (final column in entry.value) {
        sql = sql.replaceFirst(RegExp(',\\s*$column [^,\\n]*'), '');
      }
      await db.execute(sql);
    }
    return db;
  }

  test('le palier courant est au moins 204', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(204));
  });

  test('une base v203 reçoit tables et colonnes ; rejouable', () async {
    final db = await v203Base();
    addTearDown(db.close);
    expect(await columnsOf(db, 'payments'), isNot(contains('change_given')));

    await migrateTenantDatabase(db, 203);
    await migrateTenantDatabase(db, 203);

    for (final entry in _added.entries) {
      expect(await columnsOf(db, entry.key), containsAll(entry.value));
    }
    for (final table in const [
      'ref_fee_items',
      'refund_dues',
      'finance_dashboard_cache',
    ]) {
      expect(await columnsOf(db, table), isNotEmpty, reason: table);
    }
  });

  test('montée ou créée à neuf : mêmes colonnes, dans le même ordre', () async {
    final migrated = await v203Base();
    addTearDown(migrated.close);
    await migrateTenantDatabase(migrated, 203);

    final fresh = await _openDb();
    addTearDown(fresh.close);
    for (final table in _added.keys) {
      await fresh.execute(createSql(table));
      expect(
        await columnsOf(migrated, table),
        await columnsOf(fresh, table),
        reason: table,
      );
    }
  });
}
