import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v214 — Trésorerie v2 : les dernières réponses du serveur.
void main() {
  sqfliteFfiInit();

  Future<Database> openDb() => databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(singleInstance: false),
  );

  Future<List<Map<String, Object?>>> columnsOf(Database on) =>
      on.rawQuery('PRAGMA table_info(treasury_snapshots)');

  test('le palier courant est au moins 214', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(214));
  });

  test('une base v213 reçoit la table d’une base neuve ; rejouable', () async {
    final migrated = await openDb();
    addTearDown(migrated.close);
    await migrateTenantDatabase(migrated, 213);
    await migrateTenantDatabase(migrated, 213);

    final fresh = await openDb();
    addTearDown(fresh.close);
    await fresh.execute(
      buildOfflineSchema()
          .firstWhere((t) => t.name == 'treasury_snapshots')
          .createTableSql,
    );
    expect(await columnsOf(migrated), await columnsOf(fresh));
    expect(await columnsOf(migrated), isNotEmpty);
  });
}
