import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v203 — Dossier d'un élève v2 : première scolarisation, auteur de la
/// confirmation, journal du dossier, auteurs des désactivations, des pièces et
/// de la photo ; re-tirage des flux qui portent ces champs.
Future<Database> _openDb() => databaseFactoryFfi.openDatabase(
  inMemoryDatabasePath,
  options: OpenDatabaseOptions(singleInstance: false),
);

/// Les colonnes ajoutées par le palier, par table.
const _added = <String, List<String>>{
  'enrollments': [
    'first_schooling',
    'confirmed_by_id',
    'confirmed_by_name',
    'dossier_pending_sections',
    'dossier_saved_at',
    // Palier v206, monté par le même rejeu.
    'confirmed_not_duplicate',
  ],
  'enrollment_suspensions': [
    'suspended_by_user_id',
    'suspended_by_user_name',
    'reactivated_by_user_id',
    'reactivated_by_user_name',
  ],
  'student_documents': ['created_by_id', 'created_by_name'],
  'student_photos': ['updated_by_id', 'updated_by_name'],
};

void main() {
  sqfliteFfiInit();

  Future<List<String>> columnsOf(Database on, String table) async => [
    for (final row in await on.rawQuery('PRAGMA table_info($table)'))
      row['name'] as String,
  ];

  String createSql(String table) =>
      buildOfflineSchema().firstWhere((t) => t.name == table).createTableSql;

  /// Les tables telles qu'au palier 202 : sans les colonnes du palier.
  Future<Database> v202Base() async {
    final db = await _openDb();
    for (final entry in _added.entries) {
      var sql = createSql(entry.key);
      for (final column in entry.value) {
        sql = sql.replaceFirst(RegExp(',\\s*$column [A-Z][^,\\n]*'), '');
      }
      await db.execute(sql);
    }
    return db;
  }

  test('le palier 203 est franchi', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(203));
  });

  test('une base v202 reçoit colonnes et journal ; rejouable', () async {
    final db = await v202Base();
    addTearDown(db.close);
    expect(
      await columnsOf(db, 'enrollments'),
      isNot(contains('first_schooling')),
    );

    await migrateTenantDatabase(db, 202);
    await migrateTenantDatabase(db, 202);

    for (final entry in _added.entries) {
      expect(await columnsOf(db, entry.key), containsAll(entry.value));
    }
    expect(
      await columnsOf(db, 'enrollment_dossier_events'),
      containsAll(['id', 'enrollment_id', 'kind', 'sections', 'author_name']),
    );
  });

  test('base montée et base créée à neuf : mêmes colonnes', () async {
    final migrated = await v202Base();
    addTearDown(migrated.close);
    await migrateTenantDatabase(migrated, 202);

    final fresh = await _openDb();
    addTearDown(fresh.close);
    for (final table in _added.keys) {
      await fresh.execute(createSql(table));
    }
    for (final table in _added.keys) {
      expect(
        await columnsOf(migrated, table),
        await columnsOf(fresh, table),
        reason: table,
      );
    }
  });

  test('un ancien dossier vaut « pas première scolarisation »', () async {
    final db = await v202Base();
    addTearDown(db.close);
    await db.insert('enrollments', {
      'id': 'e1',
      'student_id': 's1',
      'enrollment_type': 'NEW_ENROLLMENT',
      'status': 'COMPLETED',
      'academic_year_id': 'y1',
      'enrollment_date': '2026-09-01',
    });
    await migrateTenantDatabase(db, 202);
    final row = (await db.query('enrollments')).single;
    expect(row['first_schooling'], 0);
  });

  test('les flux porteurs des nouveaux champs oublient leur curseur ; les '
      'autres le gardent', () async {
    final db = await v202Base();
    addTearDown(db.close);
    await db.execute(
      'CREATE TABLE sync_meta (resource TEXT PRIMARY KEY, cursor TEXT)',
    );
    const forgotten = [
      'enrollment_snapshots',
      'enrollments',
      'enrollment_suspensions@school-1',
      'student_documents@school-1',
      'student_photos@school-1',
      // Palier v207 (Finances v2), monté par le même rejeu : le barème descend
      // avec le référentiel.
      'enrollment_referential@school-1',
    ];
    const kept = [
      'pre_enrollments@school-1',
      'enrollment_dossier_events@school-1',
    ];
    for (final resource in [...forgotten, ...kept]) {
      await db.insert('sync_meta', {'resource': resource, 'cursor': 'c'});
    }

    await migrateTenantDatabase(db, 202);

    final left = [
      for (final r in await db.query('sync_meta')) r['resource']! as String,
    ];
    expect(left, unorderedEquals(kept));
  });

  test('sans table sync_meta : le palier passe', () async {
    final db = await v202Base();
    addTearDown(db.close);
    await migrateTenantDatabase(db, 202);
    expect(await columnsOf(db, 'enrollments'), contains('dossier_saved_at'));
  });
}
