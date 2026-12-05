import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/data/stats/expense_stats_wire.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_window.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_stats_repository.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_dashboard_cubit.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_period_memory.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_register_state.dart';

import '../../data/stats/expense_stats_fixture.dart';

class _MockRepository extends Mock implements ExpenseStatsRepository {}

final _today = DateTime(2026, 12, 22);
final ExpenseStatsDashboard _dashboard = ExpenseStatsWire.dashboard(
  expenseStatsJson(),
);

void main() {
  late _MockRepository repository;
  late ExpensePeriodMemory memory;

  setUpAll(() {
    registerFallbackValue(
      ExpenseStatsWindow.of(
        const ExpensePeriod(),
        ExpenseDateRange(from: _today, to: _today),
      ),
    );
  });

  setUp(() {
    repository = _MockRepository();
    memory = ExpensePeriodMemory();
    when(
      () => repository.previousAcademicYearId(),
    ).thenAnswer((_) async => 'y-prev');
    when(() => repository.localTypes()).thenAnswer((_) async => const {});
    when(
      () => repository.dashboard(any()),
    ).thenAnswer((_) async => Right(_dashboard));
  });

  ExpenseDashboardCubit cubit() => ExpenseDashboardCubit(
    repository: repository,
    memory: memory,
    now: () => _today,
  );

  ExpenseStatsWindow lastWindow() =>
      verify(() => repository.dashboard(captureAny())).captured.last
          as ExpenseStatsWindow;

  test('lit la période partagée et demande son mois au serveur', () async {
    memory.period = const ExpensePeriod(offset: -1);
    final c = cubit();
    await c.load();
    expect(c.state.status, ExpenseLoadStatus.ready);
    expect(c.state.dashboard, _dashboard);
    expect(lastWindow().toQueryParameters(), {
      'period': 'month',
      'month': '2026-11',
    });
    // La barre affiche les bornes du serveur, pas celles résolues ici.
    expect(c.state.shownRange.from, DateTime(2026, 12, 1));
    await c.close();
  });

  test('année précédente : ancrée sur l\'id du référentiel', () async {
    final c = cubit();
    c.setGranularity(ExpenseGranularity.schoolYear);
    await pumpEventQueue();
    expect(lastWindow().toQueryParameters(), {'period': 'year'});
    expect(c.state.canGoBack, isTrue);

    c.previousPeriod();
    await pumpEventQueue();
    expect(lastWindow().toQueryParameters(), {
      'period': 'year',
      'academicYearId': 'y-prev',
    });
    expect(c.state.canGoBack, isFalse);
    expect(memory.period.offset, -1);
    await c.close();
  });

  test('une année que le référentiel ne nomme pas est ramenée, jamais '
      'demandée sans id', () async {
    when(
      () => repository.previousAcademicYearId(),
    ).thenAnswer((_) async => null);
    memory.period = const ExpensePeriod(
      granularity: ExpenseGranularity.schoolYear,
      offset: -3,
    );
    final c = cubit();
    await c.load();
    expect(c.state.period.offset, 0);
    // Ramenée ici, la période du registre n'est pas réécrite.
    expect(memory.period.offset, -3);
    expect(lastWindow().toQueryParameters(), {'period': 'year'});
    expect(c.state.canGoBack, isFalse);
    await c.close();
  });

  test(
    'une réponse arrivée après un changement de période est jetée',
    () async {
      final slow = Completer<Either<Failure, ExpenseStatsDashboard>>();
      final c = cubit();
      when(() => repository.dashboard(any())).thenAnswer((_) => slow.future);
      final first = c.load();
      await pumpEventQueue();
      when(
        () => repository.dashboard(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure('hors ligne')));
      c.setGranularity(ExpenseGranularity.week);
      await pumpEventQueue();
      slow.complete(Right(_dashboard));
      await first;
      expect(c.state.status, ExpenseLoadStatus.failure);
      expect(c.state.period.granularity, ExpenseGranularity.week);
      expect(c.state.dashboard, isNull);
      await c.close();
    },
  );

  test('un échec se lit, et « Réessayer » relance la même période', () async {
    when(
      () => repository.dashboard(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure('hors ligne')));
    final c = cubit();
    await c.load();
    expect(c.state.status, ExpenseLoadStatus.failure);
    when(
      () => repository.dashboard(any()),
    ).thenAnswer((_) async => Right(_dashboard));
    await c.retry();
    expect(c.state.status, ExpenseLoadStatus.ready);
    await c.close();
  });

  test(
    '« Voir le mois entier » depuis une semaine passée ouvre SON mois',
    () async {
      final c = cubit();
      await c.load();
      c.setPeriod(
        const ExpensePeriod(granularity: ExpenseGranularity.week, offset: -4),
      );
      await pumpEventQueue();
      c.showWholeMonth();
      await pumpEventQueue();
      expect(memory.period, const ExpensePeriod(offset: -1));
      await c.close();
    },
  );

  test('fermé pendant la lecture : rien n\'est émis après', () async {
    final c = cubit();
    final loading = c.load();
    await c.close();
    await loading;
    expect(c.state.status, isNot(ExpenseLoadStatus.ready));
  });
}
