import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:school_app_flutter/features/hr_presence/data/local/hr_absence_retention_dao.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v215 — RH · Présences v2 : les absences que l'on choisit de retenir.
void main() {
  sqfliteFfiInit();

  test('le palier courant est au moins 215', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(215));
  });

  test('une base v213 reçoit la table ; rejouable, scopée école', () async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    addTearDown(db.close);
    await migrateTenantDatabase(db, 213);
    await migrateTenantDatabase(db, 213);

    final dao = HrAbsenceRetentionDao(db);
    await dao.retain('s', [
      (staffMemberId: 'a', day: '2026-09-04'),
      (staffMemberId: 'a', day: '2026-10-01'),
    ], nowMs: 1);
    await dao.retain('autre', [
      (staffMemberId: 'b', day: '2026-09-04'),
    ], nowMs: 1);
    expect(await dao.ofMonth('s', '2026-09'), {'a|2026-09-04'});

    expect(await db.query('staff_attendance_documents'), isEmpty);

    await dao.forget('s', 'a', '2026-09-04');
    expect(await dao.ofMonth('s', '2026-09'), isEmpty);
  });
}
