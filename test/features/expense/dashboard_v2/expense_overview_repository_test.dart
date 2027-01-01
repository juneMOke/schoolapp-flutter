import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/data/expense_overview_cache_dao.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/data/expense_overview_repository_impl.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview_todo.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';

import 'overview_fixtures.dart';

class _Dio extends Mock implements Dio {}

class _Connectivity extends Mock implements ConnectivityService {}

class _MemoryCache implements ExpenseOverviewCacheDao {
  final rows = <String, Map<String, dynamic>>{};

  @override
  Future<Map<String, dynamic>?> read({
    required String schoolId,
    required String questionKey,
  }) async => rows['$schoolId|$questionKey'];

  @override
  Future<void> write({
    required String schoolId,
    required String questionKey,
    required Map<String, dynamic> payload,
    required DateTime fetchedAt,
  }) async => rows['$schoolId|$questionKey'] = payload;
}

void main() {
  const year = ExpenseRegisterPeriod(ExpenseRegisterScope.year);
  late _Dio dio;
  late _Connectivity connectivity;
  late CurrentUserContext user;
  late ExpenseOverviewRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(Options()));

  setUp(() {
    dio = _Dio();
    connectivity = _Connectivity();
    user = CurrentUserContext()..set('u1', schoolId: 'school-1');
    when(connectivity.isOnline).thenAnswer((_) async => true);
    repository = ExpenseOverviewRepositoryImpl(
      dio: dio,
      extras: const {},
      cache: _MemoryCache(),
      currentUser: user,
      connectivity: connectivity,
    );
  });

  void answer(Object? body) =>
      when(
        () => dio.get<Object?>(
          any(),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response(requestOptions: RequestOptions(), data: body),
      );

  void fail(DioException error) => when(
    () => dio.get<Object?>(
      any(),
      queryParameters: any(named: 'queryParameters'),
      options: any(named: 'options'),
    ),
  ).thenThrow(error);

  test('la réponse du contrat se lit entière', () async {
    answer(overviewJson());
    final result = await repository.overview(year, today: overviewToday);
    final overview = result.getOrElse(() => throw StateError('$result'));
    expect(overview.fromCache, isFalse);
    expect(overview.today, overviewToday);
    final cdf = overview.of('CDF')!;
    final usd = overview.of('USD')!;
    expect(cdf.disbursed.amount, 238200000);
    expect(usd.ofWhichSalaries!.amount, 219400);
    expect(usd.series.first.operating, 450200 - 219400);
    expect(cdf.committed, 48050000);
    expect(cdf.miscSharePercent, 41);
    expect(usd.source(ExpenseFundingSource.bank)!.tally.count, 9);
    expect(overview.toDate.toPay.oldestDays, 38);
    expect(overview.benchmarks.salariesSharePercent, {'CDF': 0, 'USD': 49});
  });

  test('un code « à traiter » inconnu est écarté, l’ordre reste', () async {
    final codes = overviewOf(overviewJson()).todo.map((t) => t.code);
    expect(codes, [
      ExpenseTodoCode.pendingLate,
      ExpenseTodoCode.flagged,
      ExpenseTodoCode.toVisa,
      ExpenseTodoCode.approvedLate,
      ExpenseTodoCode.salariesDue,
      ExpenseTodoCode.recurringDue,
      ExpenseTodoCode.miscOver15,
      ExpenseTodoCode.unusualAmount,
    ]);
  });

  test('sans le droit de la paie, les salaires sont absents, pas à zéro', () {
    final overview = overviewOf(overviewJson(salaries: false));
    expect(overview.salariesVisible, isFalse);
    expect(overview.of('USD')!.ofWhichSalaries, isNull);
    expect(overview.benchmarks.salariesSharePercent, isNull);
  });

  test('un montant manquant est un échec, jamais un zéro', () async {
    final json = overviewJson();
    (((json['currencies'] as List).first as Map)['disbursed'] as Map).remove(
      'amount',
    );
    answer(json);
    final result = await repository.overview(year, today: overviewToday);
    expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
  });

  test('hors ligne : la dernière réponse à la même question', () async {
    answer(overviewJson());
    await repository.overview(year, today: overviewToday);
    when(connectivity.isOnline).thenAnswer((_) async => false);
    final same = await repository.overview(year, today: overviewToday);
    expect(same.getOrElse(() => throw StateError('$same')).fromCache, isTrue);
    final other = await repository.overview(
      const ExpenseRegisterPeriod(ExpenseRegisterScope.month),
      today: overviewToday,
    );
    expect(other.fold((f) => f, (_) => null), isA<NetworkFailure>());
  });

  test('la coupure en vol rend aussi la photo', () async {
    answer(overviewJson());
    await repository.overview(year, today: overviewToday);
    fail(DioException(requestOptions: RequestOptions()));
    final result = await repository.overview(year, today: overviewToday);
    expect(result.isRight(), isTrue);
  });

  test('un refus du serveur ne se cache pas derrière la photo', () async {
    answer(overviewJson());
    await repository.overview(year, today: overviewToday);
    fail(
      DioException(
        requestOptions: RequestOptions(),
        error: const ServerFailure('non'),
      ),
    );
    final result = await repository.overview(year, today: overviewToday);
    expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
  });

  test('la photo d’un compte ne s’ouvre pas pour un autre', () async {
    answer(overviewJson());
    await repository.overview(year, today: overviewToday);
    user.set('u2', schoolId: 'school-1');
    when(connectivity.isOnline).thenAnswer((_) async => false);
    final result = await repository.overview(year, today: overviewToday);
    expect(result.isLeft(), isTrue);
  });

  test('chaque période pose sa question, ancrée au jour de l’école', () {
    Map<String, dynamic> q(ExpenseRegisterPeriod period) =>
        ExpenseOverviewRepositoryImpl.queryOf(period, overviewToday);
    expect(q(const ExpenseRegisterPeriod(ExpenseRegisterScope.today)), {
      'period': 'day',
      'date': '2026-09-05',
    });
    expect(q(const ExpenseRegisterPeriod(ExpenseRegisterScope.week)), {
      'period': 'week',
      'week': '2026-W36',
    });
    expect(q(const ExpenseRegisterPeriod(ExpenseRegisterScope.month)), {
      'period': 'month',
      'month': '2026-09',
    });
    expect(q(year), {'period': 'year'});
    expect(
      q(
        ExpenseRegisterPeriod.custom(
          ExpenseDateRange(
            from: DateTime(2026, 8, 7),
            to: DateTime(2026, 9, 5),
          ),
        ),
      ),
      {'period': 'custom', 'from': '2026-08-07', 'to': '2026-09-05'},
    );
  });
}
