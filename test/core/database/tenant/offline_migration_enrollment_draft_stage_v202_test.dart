import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v202 — `enrollments.draft_stage` et `draft_started_at`, l'étape et
/// le début d'un brouillon (Première inscription v2, F1).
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

  Future<Database> v201Base() async {
    final db = await _openDb();
    final enrollments = buildOfflineSchema().firstWhere(
      (t) => t.name == 'enrollments',
    );
    // La table telle qu'au palier 201 : sans les deux colonnes, ni celles
    // des paliers suivants (v203).
    await db.execute(
      enrollments.createTableSql
          .replaceFirst(',\n      draft_stage TEXT', '')
          .replaceFirst(',\n      draft_started_at INTEGER', '')
          .replaceFirst(
            RegExp(
              r',\s*first_schooling[\s\S]*confirmed_not_duplicate INTEGER NOT NULL DEFAULT 0',
            ),
            '',
          ),
    );
    return db;
  }

  test('le palier courant est au moins 202', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(202));
  });

  test('une base v201 reçoit les deux colonnes ; rejouable', () async {
    final db = await v201Base();
    addTearDown(db.close);
    expect(await columnsOf(db, 'enrollments'), isNot(contains('draft_stage')));

    await migrateTenantDatabase(db, 201);
    await migrateTenantDatabase(db, 201);

    expect(
      await columnsOf(db, 'enrollments'),
      containsAll(['draft_stage', 'draft_started_at']),
    );
  });

  test(
    'une base montée et une base créée à neuf ont les mêmes colonnes',
    () async {
      final migrated = await v201Base();
      addTearDown(migrated.close);
      await migrateTenantDatabase(migrated, 201);

      final fresh = await _openDb();
      addTearDown(fresh.close);
      await fresh.execute(
        buildOfflineSchema()
            .firstWhere((t) => t.name == 'enrollments')
            .createTableSql,
      );

      expect(
        await columnsOf(migrated, 'enrollments'),
        await columnsOf(fresh, 'enrollments'),
      );
    },
  );
}
