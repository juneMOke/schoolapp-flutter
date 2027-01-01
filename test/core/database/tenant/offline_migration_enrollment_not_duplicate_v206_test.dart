import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v206 — Première inscription v2.2 (contrat §4c) :
/// `enrollments.confirmed_not_duplicate`.
void main() {
  sqfliteFfiInit();

  Future<Database> open() => databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(singleInstance: false),
  );

  Future<List<String>> columnsOf(Database db) async => [
    for (final r in await db.rawQuery('PRAGMA table_info(enrollments)'))
      r['name'] as String,
  ];

  String createSql() => buildOfflineSchema()
      .firstWhere((t) => t.name == 'enrollments')
      .createTableSql;

  test('le palier 206 est franchi', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(206));
  });

  test('une base v203 reçoit la colonne, à faux ; rejouable', () async {
    final db = await open();
    addTearDown(db.close);
    await db.execute(
      createSql().replaceFirst(
        RegExp(r',\s*confirmed_not_duplicate [A-Z][^,\n]*'),
        '',
      ),
    );
    await db.insert('enrollments', {
      'id': 'e1',
      'student_id': 's1',
      'academic_year_id': 'y',
      'enrollment_type': 'NEW_ENROLLMENT',
      'status': 'IN_PROGRESS',
      'enrollment_date': '2026-09-01',
    });
    await migrateTenantDatabase(db, 203);
    await migrateTenantDatabase(db, 203);
    expect(await columnsOf(db), contains('confirmed_not_duplicate'));
    final row = (await db.query('enrollments')).single;
    expect(row['confirmed_not_duplicate'], 0);
  });
}
