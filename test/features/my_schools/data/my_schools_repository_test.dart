import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/database/schema/auth_offline_schema.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/my_schools/data/account_cache_dao.dart';
import 'package:school_app_flutter/features/my_schools/data/my_schools_api.dart';
import 'package:school_app_flutter/features/my_schools/data/my_schools_repository_impl.dart';
import 'package:school_app_flutter/features/my_schools/data/my_schools_wire.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../my_schools_samples.dart';

class _MockApi extends Mock implements MySchoolsApi {}

class _MockConnectivity extends Mock implements ConnectivityService {}

class _MockUser extends Mock implements CurrentUserContext {}

void main() {
  late Database db;
  late _MockApi api;
  late _MockConnectivity connectivity;
  late _MockUser user;
  late MySchoolsRepositoryImpl repository;
  final now = DateTime(2026, 12, 11, 10);

  setUp(() async {
    sqfliteFfiInit();
    db = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    await db.execute(accountCacheTable.createTableSql);
    api = _MockApi();
    connectivity = _MockConnectivity();
    user = _MockUser();
    when(() => user.uid).thenReturn('u1');
    when(() => connectivity.isOnline()).thenAnswer((_) async => true);
    when(() => api.schools()).thenAnswer((_) async => mySchoolsJson());
    repository = MySchoolsRepositoryImpl(
      api: api,
      cache: AccountCacheDao(db),
      currentUser: user,
      connectivity: connectivity,
      now: () => now,
    );
  });
  tearDown(() => db.close());

  DioException unreachable() => DioException(
    requestOptions: RequestOptions(path: '/'),
    type: DioExceptionType.connectionError,
  );

  DioException answered(int status) => DioException(
    requestOptions: RequestOptions(path: '/'),
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: RequestOptions(path: '/'),
      statusCode: status,
    ),
  );

  test('les dollars passent avant les francs, quel que soit le serveur', () {
    final board = MySchoolsWire.dashboard({
      ...dashboardJson(),
      'schools': <Object?>[],
      'totals': {
        'money': [
          {'currency': 'CDF', 'recoveryPercent': 84},
          {'currency': 'USD', 'recoveryPercent': 63},
        ],
      },
    });
    expect(board.totals.money.map((m) => m.currency), ['USD', 'CDF']);
    final school = MySchoolsWire.school({
      ...((dashboardJson()['schools']! as List).first as Map<String, dynamic>),
      'recovery': {
        'level': 'WATCH',
        'byCurrency': [
          {'currency': 'CDF', 'percent': 84},
          {'currency': 'USD', 'percent': 63},
        ],
      },
    });
    expect(school.recovery!.byCurrency.map((c) => c.currency), ['USD', 'CDF']);
  });

  test('en ligne : la réponse du serveur, sans date de copie', () async {
    final answer = (await repository.schools()).getOrElse(() => fail('échec'));
    expect(answer.isCopy, isFalse);
    expect(answer.value.schools, hasLength(4));
    expect(answer.value.lastOpenedId, 'go');
  });

  test('sans réseau : la dernière liste lue, et sa date', () async {
    await repository.schools();
    when(() => connectivity.isOnline()).thenAnswer((_) async => false);
    final answer = (await repository.schools()).getOrElse(() => fail('échec'));
    expect(answer.savedAt, now);
    expect(answer.value.schools, hasLength(4));
  });

  test('serveur injoignable : la copie aussi', () async {
    await repository.schools();
    when(() => api.schools()).thenThrow(unreachable());
    final answer = (await repository.schools()).getOrElse(() => fail('échec'));
    expect(answer.isCopy, isTrue);
  });

  test(
    'une erreur RENDUE par le serveur ne se cache pas sous la copie',
    () async {
      await repository.schools();
      when(() => api.schools()).thenThrow(answered(500));
      expect((await repository.schools()).isLeft(), isTrue);
    },
  );

  test('sans réseau ni copie : un échec réseau', () async {
    when(() => connectivity.isOnline()).thenAnswer((_) async => false);
    final answer = await repository.schools();
    expect(
      answer.swap().getOrElse(() => fail('réussi')),
      isA<NetworkFailure>(),
    );
  });

  test('un compte ne relit jamais la copie d un autre', () async {
    await repository.schools();
    when(() => user.uid).thenReturn('u2');
    when(() => connectivity.isOnline()).thenAnswer((_) async => false);
    expect(await repository.savedSchools(), isNull);
    expect((await repository.schools()).isLeft(), isTrue);
  });

  test('chaque période garde ses chiffres', () async {
    when(
      () => api.dashboard(CollectionPeriod.currentMonth),
    ).thenAnswer((_) async => dashboardJson());
    await repository.dashboard(CollectionPeriod.currentMonth);
    expect(
      await repository.savedDashboard(CollectionPeriod.currentMonth),
      isNotNull,
    );
    expect(
      await repository.savedDashboard(CollectionPeriod.previousMonth),
      isNull,
    );
  });
}
