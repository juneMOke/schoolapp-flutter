import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v220 — Tableau de bord de la paie : la dernière réponse du serveur.
void main() {
  sqfliteFfiInit();

  Future<Database> openDb() => databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(singleInstance: false),
  );

  Future<List<Map<String, Object?>>> columnsOf(Database on) =>
      on.rawQuery('PRAGMA table_info(payroll_dashboard_cache)');

  test('le palier courant est au moins 220', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(220));
  });

  test('une base v219 reçoit la table d’une base neuve ; rejouable', () async {
    final migrated = await openDb();
    addTearDown(migrated.close);
    await migrateTenantDatabase(migrated, 219);
    await migrateTenantDatabase(migrated, 219);

    final fresh = await openDb();
    addTearDown(fresh.close);
    await fresh.execute(
      buildOfflineSchema()
          .firstWhere((t) => t.name == 'payroll_dashboard_cache')
          .createTableSql,
    );
    expect(await columnsOf(migrated), await columnsOf(fresh));
    expect(await columnsOf(migrated), isNotEmpty);
  });
}
