import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_dashboard_repository.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_snapshots.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_pending_probe.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_evolution_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_overview_cubit.dart';

import '../../treasury_fixtures.dart';

class _MockRepository extends Mock implements TreasuryDashboardRepository {}

class _MockSnapshots extends Mock implements TreasurySnapshots {}

class _MockProbe extends Mock implements CashPendingProbe {}

void main() {
  late _MockRepository repo;
  late _MockSnapshots snapshots;
  late _MockProbe probe;
  late TreasuryOverviewCubit cubit;
  final now = DateTime(2026, 10, 22, 14);
  final photoAt = DateTime(2026, 10, 22, 9, 5);

  setUpAll(() {
    registerFallbackValue(TreasuryCurrency.usd);
    registerFallbackValue(EvolutionPeriod.month);
  });

  setUp(() {
    repo = _MockRepository();
    snapshots = _MockSnapshots();
    probe = _MockProbe();
    when(() => probe.pendingFor(any())).thenAnswer((_) async => 2);
    when(
      () => snapshots.overview(),
    ).thenAnswer((_) async => (value: treasuryOverview(), at: photoAt));
    cubit = TreasuryOverviewCubit(
      repo,
      snapshots: snapshots,
      pending: probe,
      now: () => now,
    );
  });
  tearDown(() => cubit.close());

  void answer(Either<Failure, TreasuryOverview> result) =>
      when(() => repo.overview()).thenAnswer((_) async => result);

  test('en ligne : les chiffres du serveur, sans photo', () async {
    answer(Right(treasuryOverview()));
    await cubit.load();
    expect(cubit.state.status, TreasuryOverviewStatus.ready);
    expect(cubit.state.snapshotAt, isNull);
    expect(cubit.state.readAt, now);
    expect(cubit.state.pending, 4);
  });

  test('sans réseau : la dernière photo, à son heure', () async {
    answer(const Left(NetworkFailure()));
    await cubit.load();
    expect(cubit.state.status, TreasuryOverviewStatus.ready);
    expect(cubit.state.snapshotAt, photoAt);
    expect(cubit.state.readAt, photoAt);
  });

  test('un refus ou une panne ne se replie jamais sur la photo', () async {
    for (final failure in const [
      AuthFailure('x'),
      ServerFailure(),
      UnauthorizedFailure(),
    ]) {
      answer(Left(failure));
      await cubit.load();
      expect(cubit.state.status, TreasuryOverviewStatus.failure);
      expect(cubit.state.overview, isNull);
    }
    verifyNever(() => snapshots.overview());
  });

  test('sans réseau ni photo : l’échec réseau', () async {
    when(() => snapshots.overview()).thenAnswer((_) async => null);
    answer(const Left(NetworkFailure()));
    await cubit.load();
    expect(cubit.state.failure, const NetworkFailure());
  });

  test('relire ne repasse pas par le squelette', () async {
    answer(Right(treasuryOverview()));
    await cubit.load();
    final seen = <TreasuryOverviewStatus>[];
    final sub = cubit.stream.listen((s) => seen.add(s.status));
    answer(const Left(NetworkFailure()));
    await cubit.load();
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();
    expect(seen, [TreasuryOverviewStatus.ready]);
  });

  test('l’évolution retombe sur la photo de la même période', () async {
    when(
      () => repo.evolution(
        any(),
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    when(
      () => snapshots.evolution(EvolutionPeriod.month),
    ).thenAnswer((_) async => (value: treasuryEvolution(), at: photoAt));
    when(
      () => snapshots.evolution(EvolutionPeriod.week),
    ).thenAnswer((_) async => null);
    final evolution = TreasuryEvolutionCubit(
      repo,
      today: demoDay,
      snapshots: snapshots,
    );
    addTearDown(evolution.close);
    await evolution.load();
    expect(evolution.state.status, TreasuryEvolutionStatus.ready);
    expect(evolution.state.snapshotAt, photoAt);
    await evolution.periodChanged(EvolutionPeriod.week);
    expect(evolution.state.status, TreasuryEvolutionStatus.failure);
    expect(evolution.state.snapshotAt, isNull);
  });
}
