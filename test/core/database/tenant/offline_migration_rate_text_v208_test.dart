import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v208 — Encaissement v2 : le taux exact d'une ligne de perçu
/// (`payment_tenders.rate_text`, avenant A2).
void main() {
  sqfliteFfiInit();

  Future<Database> openDb() => databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(singleInstance: false),
  );

  Future<List<String>> columnsOf(Database on) async => [
    for (final row in await on.rawQuery('PRAGMA table_info(payment_tenders)'))
      row['name'] as String,
  ];

  String createSql() => buildOfflineSchema()
      .firstWhere((t) => t.name == 'payment_tenders')
      .createTableSql;

  test('le palier courant est au moins 208', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(208));
  });

  test(
    'une base v207 reçoit la colonne, à la même place ; rejouable',
    () async {
      final migrated = await openDb();
      addTearDown(migrated.close);
      await migrated.execute(
        createSql().replaceFirst(RegExp(r',\s*rate_text [^,\n]*'), ''),
      );
      expect(await columnsOf(migrated), isNot(contains('rate_text')));

      await migrateTenantDatabase(migrated, 207);
      await migrateTenantDatabase(migrated, 207);

      final fresh = await openDb();
      addTearDown(fresh.close);
      await fresh.execute(createSql());
      expect(await columnsOf(migrated), await columnsOf(fresh));
      expect(await columnsOf(migrated), contains('rate_text'));
    },
  );
}
