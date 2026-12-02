import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_filter.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/repositories/fees_dashboard_repository.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_dashboard_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_payments_cubit.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';

import '../fixtures/fees_fixtures.dart';

class _MockRepo extends Mock implements FeesDashboardRepository {}

void main() {
  late _MockRepo repo;

  setUpAll(() {
    registerFallbackValue(const TillWindow.day());
    registerFallbackValue(FeesPaymentsFilter.none);
  });

  setUp(() => repo = _MockRepo());

  group('FeesDashboardCubit', () {
    test('succès : les chiffres de la fenêtre demandée', () async {
      when(
        () => repo.dashboard(any()),
      ).thenAnswer((_) async => Right(feesDashboardFixture()));
      final cubit = FeesDashboardCubit(repo);

      await cubit.load(const TillWindow.month());

      expect(cubit.state.status, FeesDashboardStatus.success);
      expect(cubit.state.window, const TillWindow.month());
      expect(cubit.state.dashboard?.receiptCount, 63);
      await cubit.close();
    });

    test('une réponse périmée est jetée', () async {
      final slow = Completer<Either<Failure, FeesDashboard>>();
      when(
        () => repo.dashboard(const TillWindow.month()),
      ).thenAnswer((_) => slow.future);
      when(
        () => repo.dashboard(const TillWindow.day()),
      ).thenAnswer((_) async => const Left(NetworkFailure('off')));
      final cubit = FeesDashboardCubit(repo);

      final first = cubit.load(const TillWindow.month());
      await cubit.load(const TillWindow.day());
      slow.complete(Right(feesDashboardFixture()));
      await first;

      expect(cubit.state.window, const TillWindow.day());
      expect(cubit.state.status, FeesDashboardStatus.failure);
      expect(cubit.state.dashboard, isNull);
      await cubit.close();
    });
  });

  group('FeesPaymentsCubit', () {
    FeesPaymentsPage pageOf(int totalPages, {int items = 1}) =>
        FeesPaymentsPage(
          items: items == 0
              ? const []
              : feesPaymentsFixture().items.take(items).toList(),
          page: 0,
          size: 8,
          totalElements: totalPages * 8,
          totalPages: totalPages,
        );

    test('un filtre ramène à la première page', () async {
      when(
        () => repo.payments(
          any(),
          any(),
          page: any(named: 'page'),
          size: any(named: 'size'),
        ),
      ).thenAnswer((_) async => Right(pageOf(5)));
      final cubit = FeesPaymentsCubit(repo, pageSize: 8);

      await cubit.apply(window: const TillWindow.day(), pageIndex: 3);
      expect(cubit.state.pageIndex, 3);

      await cubit.setFilter(const FeesPaymentsFilter(currency: 'USD'));
      expect(cubit.state.pageIndex, 0);
      verify(
        () => repo.payments(
          const TillWindow.day(),
          const FeesPaymentsFilter(currency: 'USD'),
          page: 0,
          size: 8,
        ),
      ).called(1);
      await cubit.close();
    });

    test('une page au-delà de la dernière retombe sur la dernière', () async {
      when(
        () => repo.payments(any(), any(), page: 9, size: any(named: 'size')),
      ).thenAnswer((_) async => Right(pageOf(2, items: 0)));
      when(
        () => repo.payments(any(), any(), page: 1, size: any(named: 'size')),
      ).thenAnswer((_) async => Right(pageOf(2)));
      final cubit = FeesPaymentsCubit(repo, pageSize: 8);

      await cubit.apply(window: const TillWindow.day(), pageIndex: 9);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.pageIndex, 1);
      expect(cubit.state.status, FeesPaymentsStatus.success);
      await cubit.close();
    });

    test('un 403 reste dans l’état de la liste', () async {
      when(
        () => repo.payments(
          any(),
          any(),
          page: any(named: 'page'),
          size: any(named: 'size'),
        ),
      ).thenAnswer((_) async => const Left(UnauthorizedFailure('403')));
      final cubit = FeesPaymentsCubit(repo, pageSize: 8);

      await cubit.apply(window: const TillWindow.day());

      expect(cubit.state.status, FeesPaymentsStatus.failure);
      expect(cubit.state.failure, isA<UnauthorizedFailure>());
      await cubit.close();
    });

    test('la même fenêtre ne relit pas la liste', () async {
      when(
        () => repo.payments(
          any(),
          any(),
          page: any(named: 'page'),
          size: any(named: 'size'),
        ),
      ).thenAnswer((_) async => Right(pageOf(1)));
      final cubit = FeesPaymentsCubit(repo, pageSize: 8);

      await cubit.apply(window: const TillWindow.week());
      await cubit.setWindow(const TillWindow.week());

      verify(
        () => repo.payments(
          any(),
          any(),
          page: any(named: 'page'),
          size: any(named: 'size'),
        ),
      ).called(1);
      await cubit.close();
    });

    test(
      'la même question déjà chargée n’est pas reposée, sauf forcée',
      () async {
        when(
          () => repo.payments(
            any(),
            any(),
            page: any(named: 'page'),
            size: any(named: 'size'),
          ),
        ).thenAnswer((_) async => Right(pageOf(3)));
        final cubit = FeesPaymentsCubit(repo, pageSize: 8);

        await cubit.apply(window: const TillWindow.day(), pageIndex: 1);
        await cubit.apply(window: const TillWindow.day(), pageIndex: 1);
        verify(() => repo.payments(any(), any(), page: 1, size: 8)).called(1);

        await cubit.apply(
          window: const TillWindow.day(),
          pageIndex: 1,
          force: true,
        );
        verify(() => repo.payments(any(), any(), page: 1, size: 8)).called(1);
        await cubit.close();
      },
    );
  });

  test('ensure ne recharge pas une fenêtre déjà affichée', () async {
    when(
      () => repo.dashboard(any()),
    ).thenAnswer((_) async => Right(feesDashboardFixture()));
    final cubit = FeesDashboardCubit(repo);

    await cubit.load(const TillWindow.week());
    await cubit.ensure(const TillWindow.week());
    await cubit.ensure(const TillWindow.month());

    verify(() => repo.dashboard(const TillWindow.week())).called(1);
    verify(() => repo.dashboard(const TillWindow.month())).called(1);
    await cubit.close();
  });
}
