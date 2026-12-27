import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/database/schema/treasury_snapshots_schema.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/treasury/data/local/treasury_snapshot_store.dart';
import 'package:school_app_flutter/features/treasury/data/online/treasury_dashboard_api.dart';
import 'package:school_app_flutter/features/treasury/data/online/treasury_day_api.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _MockUser extends Mock implements CurrentUserContext {}

class _MockDio extends Mock implements Dio {}

Map<String, dynamic> _overview({String name = '2026-2027'}) => {
  'businessDate': '2026-10-22',
  'academicYear': {
    'id': 'ay-1',
    'name': name,
    'startDate': '2026-09-01',
    'endDate': '2027-07-02',
  },
  'registers': <Object?>[],
  'unclosedPastDays': 1,
  'closableToday': true,
};

Map<String, dynamic> _day(String date) => {
  'date': date,
  'businessDate': '2026-10-22',
  'dayClosed': false,
  'registers': <Object?>[],
};

void main() {
  sqfliteFfiInit();
  late Database db;
  late _MockUser user;
  late _MockDio dio;
  late TreasurySnapshotStore store;
  final at = DateTime(2026, 10, 22, 14, 32);

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    await db.execute(treasurySnapshotsTable.createTableSql);
    user = _MockUser();
    when(() => user.schoolId).thenReturn('school-a');
    dio = _MockDio();
    store = TreasurySnapshotStore(db, user, now: () => at);
  });
  tearDown(() => db.close());

  void answer(Object? body, {void Function()? before}) =>
      when(
        () => dio.get<Object?>(
          any(),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async {
        before?.call();
        return Response(data: body, requestOptions: RequestOptions());
      });

  test('la réponse lue se retrouve, datée ; la suivante la remplace', () async {
    final api = TreasuryDashboardApi(dio, const {}, snapshots: store);
    answer(_overview());
    await api.overview();
    answer(_overview(name: '2027-2028'));
    await api.overview();

    final photo = await store.overview();
    expect(photo!.at, at);
    expect(photo.value.academicYear.name, '2027-2028');
    expect(photo.value.unclosedPastDays, 1);
  });

  test('une réponse illisible ne remplace pas la photo', () async {
    final api = TreasuryDashboardApi(dio, const {}, snapshots: store);
    answer(_overview());
    await api.overview();
    answer({'businessDate': 'x'});
    await expectLater(api.overview(), throwsFormatException);
    expect((await store.overview())!.value.academicYear.name, '2026-2027');
  });

  test('l’école est celle qui a posé la question', () async {
    final api = TreasuryDashboardApi(dio, const {}, snapshots: store);
    answer(
      _overview(),
      before: () => when(() => user.schoolId).thenReturn('school-b'),
    );
    await api.overview();
    expect(await store.overview(), isNull);
    when(() => user.schoolId).thenReturn('school-a');
    expect(await store.overview(), isNotNull);
  });

  test('seule la journée en cours est gardée', () async {
    final api = TreasuryDayApi(dio, const {}, snapshots: store);
    answer(_day('2026-10-21'));
    await api.day(DateTime(2026, 10, 21));
    expect(await store.day(), isNull);
    answer(_day('2026-10-22'));
    await api.day(DateTime(2026, 10, 22));
    expect((await store.day())!.value.date, DateTime(2026, 10, 22));
  });

  test('une plage libre n’a pas de photo ; une base fermée se tait', () async {
    expect(await store.evolution(EvolutionPeriod.custom), isNull);
    await db.close();
    expect(await store.overview(), isNull);
    await store.keeping(TreasurySnapshotStore.overviewKind)(_overview());
  });

  test('une réponse lente ne remplace pas une question plus récente', () async {
    final slow = store.keeping(TreasurySnapshotStore.overviewKind);
    final fresh = store.keeping(TreasurySnapshotStore.overviewKind);
    await fresh(_overview(name: 'récente'));
    await slow(_overview(name: 'ancienne'));
    expect((await store.overview())!.value.academicYear.name, 'récente');
  });
}
