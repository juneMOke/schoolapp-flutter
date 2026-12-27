import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:school_app_flutter/features/hr_presence/data/local/hr_absence_retention_dao.dart';
import 'package:school_app_flutter/features/hr_presence/data/repositories/hr_absence_retention_repository_impl.dart';
import 'package:school_app_flutter/features/hr_presence/domain/repositories/hr_absence_retention_repository.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_absence_retention_use_cases.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  Future<(Database, HrAbsenceRetentionUseCases)> open() async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    await migrateTenantDatabase(db, 213);
    return (
      db,
      HrAbsenceRetentionUseCases(
        HrAbsenceRetentionRepositoryImpl(HrAbsenceRetentionDao(db)),
      ),
    );
  }

  test('la clé du domaine est celle de la base', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(215));
    expect(
      HrAbsenceRetentionRepository.keyOf('a', '2026-09-04'),
      HrAbsenceRetentionDao.keyOf('a', '2026-09-04'),
    );
  });

  test('retenir, relire, oublier — par école et par mois', () async {
    final (db, choices) = await open();
    addTearDown(db.close);
    await choices.retain('s', [
      (staffMemberId: 'a', day: '2026-09-04'),
      (staffMemberId: 'b', day: '2026-10-01'),
    ], nowMs: 1);

    Future<Set<String>> september(String school) async =>
        (await choices.ofMonth(
          school,
          '2026-09',
        )).fold((f) => fail('$f'), (c) => c);
    expect(await september('s'), {'a|2026-09-04'});
    expect(await september('autre'), isEmpty);

    await choices.forget('s', 'a', '2026-09-04');
    expect(await september('s'), isEmpty);
  });

  test('une base fermée rend un échec, jamais une exception', () async {
    final (db, choices) = await open();
    await db.close();
    expect((await choices.ofMonth('s', '2026-09')).isLeft(), isTrue);
  });
}
