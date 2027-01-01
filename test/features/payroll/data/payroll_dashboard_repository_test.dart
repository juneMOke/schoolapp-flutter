import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/payroll/data/dashboard/payroll_dashboard_api.dart';
import 'package:school_app_flutter/features/payroll/data/dashboard/payroll_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/payroll/data/dashboard/payroll_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../payroll_dashboard_samples.dart';

class _MockApi extends Mock implements PayrollDashboardApi {}

class _MockConnectivity extends Mock implements ConnectivityService {}

class _MockUser extends Mock implements CurrentUserContext {}

/// La dernière réponse du serveur, gardée par compte, mois et filtre.
void main() {
  sqfliteFfiInit();
  late Database db;
  late _MockApi api;
  late _MockConnectivity connectivity;
  late _MockUser user;
  late PayrollDashboardRepositoryImpl repository;

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    await db.execute(
      buildOfflineSchema()
          .firstWhere((t) => t.name == 'payroll_dashboard_cache')
          .createTableSql,
    );
    api = _MockApi();
    connectivity = _MockConnectivity();
    user = _MockUser();
    when(() => user.schoolId).thenReturn('ecole');
    when(() => user.ownerKey).thenReturn('compte@ecole');
    when(() => connectivity.isOnline()).thenAnswer((_) async => true);
    when(
      () => api.dashboard(any(), any(), any(), any()),
    ).thenAnswer((_) async => payrollDashboardSample());
    repository = PayrollDashboardRepositoryImpl(
      api: api,
      connectivity: connectivity,
      requiredAuth: const {},
      cache: PayrollDashboardCacheDao(db),
      currentUser: user,
    );
  });

  tearDown(() => db.close());

  void offline() =>
      when(() => connectivity.isOnline()).thenAnswer((_) async => false);

  Failure? failureOf(dynamic result) =>
      result.fold((Failure f) => f, (_) => null) as Failure?;

  test('hors ligne, la dernière réponse à la même question revient', () async {
    final live = await repository.read('2026-09');
    expect(live.fold((_) => null, (d) => d.fromCache), isFalse);
    offline();

    final photo = await repository.read('2026-09');
    expect(photo.fold((_) => null, (d) => d.fromCache), isTrue);
    expect(
      photo.fold((_) => null, (d) => d.situationAt),
      live.fold((_) => null, (d) => d.situationAt),
    );
  });

  test('un autre mois, un autre filtre ou un autre compte : rien', () async {
    await repository.read('2026-09');
    offline();
    expect(failureOf(await repository.read('2026-08')), isA<NetworkFailure>());
    expect(
      failureOf(
        await repository.read(
          '2026-09',
          filter: PayrollDashboardFilter.outstanding,
        ),
      ),
      isA<NetworkFailure>(),
    );
    when(() => user.ownerKey).thenReturn('autre@ecole');
    expect(failureOf(await repository.read('2026-09')), isA<NetworkFailure>());
  });

  test('une recherche ne se garde pas et ne rend pas la photo', () async {
    await repository.read('2026-09', query: 'Ruth');
    offline();
    expect(failureOf(await repository.read('2026-09')), isA<NetworkFailure>());
  });

  test('un refus du serveur n est jamais masqué par une photo', () async {
    await repository.read('2026-09');
    when(() => api.dashboard(any(), any(), any(), any())).thenThrow(
      DioException(
        requestOptions: RequestOptions(),
        error: const UnauthorizedFailure(),
      ),
    );
    expect(
      failureOf(await repository.read('2026-09')),
      isA<UnauthorizedFailure>(),
    );
  });
}
