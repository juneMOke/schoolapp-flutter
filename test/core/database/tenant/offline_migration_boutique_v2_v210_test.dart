import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v210 — Boutique v2 : stock, gestes, remises, et les colonnes neuves
/// de l'article, de la vente, de la ligne et du perçu.
void main() {
  sqfliteFfiInit();

  const added = {
    'ref_boutique_articles': [
      'product_id',
      'active',
      'stock_tracked',
      'size_scheme',
      'alert_threshold',
    ],
    'boutique_sales': [
      'cancelled_at',
      'cancelled_by_name',
      'cancellation_reason_code',
      'cancellation_note',
      'change_given_in_cents',
    ],
    'boutique_sale_lines': ['delivered_quantity'],
    'boutique_sale_tenders': ['rounding_in_cents', 'rate_text'],
  };
  const created = [
    'boutique_stock_levels',
    'boutique_stock_gestures',
    'boutique_sale_deliveries',
  ];

  Future<Database> openDb() => databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(singleInstance: false),
  );

  Future<List<String>> columnsOf(Database on, String table) async => [
    for (final row in await on.rawQuery('PRAGMA table_info($table)'))
      row['name'] as String,
  ];

  String createSql(String table) =>
      buildOfflineSchema().firstWhere((t) => t.name == table).createTableSql;

  test('le palier courant est au moins 210', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(210));
  });

  test('une base v208 devient une base neuve ; rejouable', () async {
    final migrated = await openDb();
    addTearDown(migrated.close);
    final fresh = await openDb();
    addTearDown(fresh.close);
    for (final entry in added.entries) {
      var before = createSql(entry.key);
      for (final column in entry.value) {
        before = before.replaceFirst(RegExp(',\\s*$column [^,\\n]*'), '');
      }
      await migrated.execute(before);
      await fresh.execute(createSql(entry.key));
      expect(
        await columnsOf(migrated, entry.key),
        isNot(contains(entry.value.first)),
      );
    }

    await migrateTenantDatabase(migrated, 208);
    await migrateTenantDatabase(migrated, 208);

    for (final table in added.keys) {
      expect(await columnsOf(migrated, table), await columnsOf(fresh, table));
    }
    for (final table in created) {
      expect(await columnsOf(migrated, table), isNotEmpty);
    }
  });

  test('le référentiel et les ventes se re-tirent, pas le reste', () async {
    final db = await openDb();
    addTearDown(db.close);
    await db.execute(createSql('sync_meta'));
    for (final resource in [
      'boutique_sales@s1',
      'enrollment_referential@s1',
      'finance_payments@s1',
    ]) {
      await db.insert('sync_meta', {'resource': resource});
    }
    await migrateTenantDatabase(db, 208);
    expect((await db.query('sync_meta')).map((r) => r['resource']), [
      'finance_payments@s1',
    ]);
  });
}
