import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview_repository.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/bloc/expense_overview_cubit.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_snapshot_source.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';

import 'overview_fixtures.dart';

class _Repository extends Mock implements ExpenseOverviewRepository {}

class _Source extends Mock implements ExpenseSnapshotSource {}

void main() {
  const year = ExpenseRegisterPeriod(ExpenseRegisterScope.year);
  const month = ExpenseRegisterPeriod(ExpenseRegisterScope.month);
  late _Repository repository;
  late ExpenseRegisterMemory memory;
  late ExpenseOverviewCubit cubit;

  setUpAll(() {
    registerFallbackValue(year);
    registerFallbackValue(overviewToday);
  });

  void answer(
    ExpenseRegisterPeriod period,
    Future<Either<Failure, ExpenseOverview>> Function() reply,
  ) => when(
    () => repository.overview(period, today: any(named: 'today')),
  ).thenAnswer((_) => reply());

  setUp(() {
    repository = _Repository();
    memory = ExpenseRegisterMemory();
    final source = _Source();
    when(() => source.watch(any())).thenReturn(() {});
    when(
      source.read,
    ).thenAnswer((_) async => const Right(ExpenseRegisterSnapshot.empty));
    answer(year, () async => Right(overviewOf(overviewJson())));
    answer(month, () async => Right(overviewOf(overviewJson(daily: true))));
    cubit = ExpenseOverviewCubit(
      repository: repository,
      source: source,
      memory: memory,
      today: () => overviewToday,
    );
    addTearDown(cubit.close);
  });

  test('s’ouvre sur l’année ; le Registre garde le mois', () async {
    expect(cubit.state.period, year);
    expect(memory.period, month);
    await cubit.load();
    expect(cubit.state.overview, isNotNull);
    expect(cubit.state.range!.from, DateTime(2026, 8));
  });

  test('la période choisie est partagée avec le Registre', () async {
    cubit.setPeriod(month);
    await pumpEventQueue();
    expect(memory.period, month);
    expect(cubit.state.overview!.context.period, 'month');
  });

  test('une réponse dépassée est jetée', () async {
    final slow = Completer<Either<Failure, ExpenseOverview>>();
    answer(year, () => slow.future);
    unawaited(cubit.load());
    await pumpEventQueue();
    cubit.setPeriod(month);
    await pumpEventQueue();
    slow.complete(Right(overviewOf(overviewJson())));
    await pumpEventQueue();
    expect(cubit.state.overview!.context.period, 'month');
  });

  test(
    'relire en échec garde les chiffres ; changer de période, non',
    () async {
      await cubit.load();
      answer(year, () async => const Left(NetworkFailure('coupure')));
      await cubit.refresh();
      expect(cubit.state.overview, isNotNull);
      expect(cubit.state.failure, isA<NetworkFailure>());
      answer(month, () async => const Left(NetworkFailure('coupure')));
      cubit.setPeriod(month);
      await pumpEventQueue();
      expect(cubit.state.overview, isNull);
      expect(cubit.state.failure, isA<NetworkFailure>());
    },
  );

  test('une relecture pendant le changement ne laisse pas les anciens '
      'chiffres sous la nouvelle période', () async {
    await cubit.load();
    answer(month, () async => const Left(NetworkFailure('coupure')));
    cubit.setPeriod(month);
    await cubit.refresh();
    expect(cubit.state.period, month);
    expect(cubit.state.overview, isNull);
  });

  test('« reste à payer » ouvre toutes les dates, comme la tuile', () {
    cubit.handOffToPay('Approuvé, reste à payer');
    final handoff = memory.takeHandoff()!;
    expect(handoff.period.scope, ExpenseRegisterScope.all);
    expect(handoff.filter.status, ExpenseStatus.approved);
    expect(memory.takeHandoff(), isNull);
  });

  test('un point ouvre exactement ses dépenses', () {
    cubit.handOffIds({'e1', 'e2'}, 'x', currency: 'CDF');
    final handoff = memory.takeHandoff()!;
    expect(handoff.ids, {'e1', 'e2'});
    expect(handoff.filter.currency, 'CDF');
  });

  test('une source porte sa période, son statut et sa source', () async {
    await cubit.load();
    cubit.handOffPaid(label: 'Banque', source: ExpenseFundingSource.bank);
    final handoff = memory.takeHandoff()!;
    expect(handoff.filter.source, ExpenseFundingSource.bank);
    expect(handoff.filter.status, ExpenseStatus.paid);
    expect(handoff.period.range!.from, DateTime(2026, 8));
    expect(handoff.period.range!.to, DateTime(2027, 7, 31));
  });

  test('« Cumulé » reste pendant la session', () {
    cubit.setCumulative(true);
    expect(memory.cumulative, isTrue);
  });
}
