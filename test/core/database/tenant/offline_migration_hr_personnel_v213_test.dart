import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v213 — RH · Personnel v2 : le matricule provisoire d'une fiche créée
/// sur la tablette, et la création interrompue (`staff_member_drafts`).
void main() {
  sqfliteFfiInit();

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

  test('le palier courant est au moins 213', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(213));
  });

  test(
    'une base v210 garde ses agents et reçoit le neuf ; rejouable',
    () async {
      final migrated = await openDb();
      addTearDown(migrated.close);
      await migrated.execute(
        createSql(
          'staff_members',
        ).replaceFirst(RegExp(r',\s*provisional_number [^,\n]*'), ''),
      );
      await migrated.insert('staff_members', {
        'id': 'm-1',
        'school_id': 'school-1',
        'last_name': 'KALALA',
        'first_name': 'DIDIER',
        'category': 'ENSEIGNANT',
      });

      await migrateTenantDatabase(migrated, 210);
      await migrateTenantDatabase(migrated, 210);

      final fresh = await openDb();
      addTearDown(fresh.close);
      for (final table in ['staff_members', 'staff_member_drafts']) {
        await fresh.execute(createSql(table));
        expect(await columnsOf(migrated, table), await columnsOf(fresh, table));
      }
      final row = (await migrated.query('staff_members')).single;
      expect(row['last_name'], 'KALALA');
      expect(row['provisional_number'], isNull);
    },
  );
}
