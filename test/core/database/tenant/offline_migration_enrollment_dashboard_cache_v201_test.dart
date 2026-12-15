import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v201 — `enrollment_dashboard_cache`, la photo hors ligne de la vue
/// d'ensemble du tableau de bord v2 des inscriptions (Q3). Création pure.
Future<Database> _openDb() => databaseFactoryFfi.openDatabase(
  inMemoryDatabasePath,
  options: OpenDatabaseOptions(singleInstance: false),
);

void main() {
  sqfliteFfiInit();

  Future<List<String>> columnsOf(Database on, String table) async => [
    for (final row in await on.rawQuery('PRAGMA table_info($table)'))
      row['name'] as String,
  ];

  test('le palier courant est 201', () {
    expect(AppConstants.offlineDbSchemaVersion, 201);
  });

  test('une base v200 reçoit la table, vide ; rejouable', () async {
    final db = await _openDb();
    addTearDown(db.close);

    await migrateTenantDatabase(db, 200);
    await migrateTenantDatabase(db, 200);

    expect(await db.query('enrollment_dashboard_cache'), isEmpty);
  });

  test('une base montée et une base créée à neuf ont la même table', () async {
    final migrated = await _openDb();
    addTearDown(migrated.close);
    await migrateTenantDatabase(migrated, 200);

    final fresh = await _openDb();
    addTearDown(fresh.close);
    final live = buildOfflineSchema().firstWhere(
      (t) => t.name == 'enrollment_dashboard_cache',
    );
    await fresh.execute(live.createTableSql);

    expect(
      await columnsOf(migrated, 'enrollment_dashboard_cache'),
      await columnsOf(fresh, 'enrollment_dashboard_cache'),
    );
  });
}
