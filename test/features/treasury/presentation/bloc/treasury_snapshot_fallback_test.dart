import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_register.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/cash_registers_repository.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_day_repository.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_snapshots.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_pending_probe.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_closing_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_registers_cubit.dart';

import '../../treasury_fixtures.dart';

class _MockDays extends Mock implements TreasuryDayRepository {}

class _MockRegisters extends Mock implements CashRegistersRepository {}

class _MockSnapshots extends Mock implements TreasurySnapshots {}

class _MockProbe extends Mock implements CashPendingProbe {}

/// Hors ligne, la Clôture et la Configuration montrent la dernière photo du
/// serveur ; un refus ou une panne, jamais.
void main() {
  late _MockSnapshots snapshots;
  final photoAt = DateTime(2026, 10, 22, 9, 5);
  const refusals = <Failure>[
    AuthFailure('x'),
    ServerFailure(),
    UnauthorizedFailure(),
  ];

  setUpAll(() {
    registerFallbackValue(TreasuryCurrency.usd);
    registerFallbackValue(DateTime(2026));
  });
  setUp(() => snapshots = _MockSnapshots());

  group('la journée', () {
    late _MockDays days;
    late CashClosingCubit cubit;

    setUp(() {
      days = _MockDays();
      final probe = _MockProbe();
      when(() => probe.pendingFor(any())).thenAnswer((_) async => 3);
      when(
        () => snapshots.day(),
      ).thenAnswer((_) async => (value: treasuryDay([usdDay()]), at: photoAt));
      cubit = CashClosingCubit(
        days,
        probe,
        initialDate: demoDay,
        snapshots: snapshots,
      );
    });
    tearDown(() => cubit.close());

    void answer(Failure failure) =>
        when(() => days.day(any())).thenAnswer((_) async => Left(failure));

    test(
      'sans réseau : la photo, son heure et les envois en attente',
      () async {
        answer(const NetworkFailure());
        await cubit.load();
        expect(cubit.state.status, CashClosingStatus.ready);
        expect(cubit.state.snapshotAt, photoAt);
        expect(cubit.state.pendingSync, {TreasuryCurrency.usd: 3});
      },
    );

    test('un refus ou une panne ne se replie jamais sur la photo', () async {
      for (final failure in refusals) {
        answer(failure);
        await cubit.load();
        expect(cubit.state.status, CashClosingStatus.failure);
        expect(cubit.state.day, isNull);
      }
      verifyNever(() => snapshots.day());
    });

    test(
      'une journée passée attend le réseau, jamais la photo du jour',
      () async {
        answer(const NetworkFailure());
        await cubit.load();
        await cubit.load(DateTime(2026, 10, 21));
        expect(cubit.state.status, CashClosingStatus.failure);
        expect(cubit.state.date, DateTime(2026, 10, 21));
      },
    );
  });

  group('les caisses', () {
    late _MockRegisters registers;
    late CashRegistersCubit cubit;

    setUp(() {
      registers = _MockRegisters();
      when(
        () => snapshots.registers(),
      ).thenAnswer((_) async => (value: [usdConfig], at: photoAt));
      cubit = CashRegistersCubit(registers, snapshots: snapshots);
    });
    tearDown(() => cubit.close());

    test('sans réseau : la photo et son heure', () async {
      when(
        () => registers.list(),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      await cubit.load();
      expect(cubit.state.registers, [usdConfig]);
      expect(cubit.state.snapshotAt, photoAt);
    });

    test('une lecture lente ne ramène pas le montant d’avant', () async {
      final slow = Completer<Either<Failure, List<RegisterConfig>>>();
      final fresh = configOf(usdRegister, balanceInCents: 490000);
      var calls = 0;
      when(() => registers.list()).thenAnswer(
        (_) => calls++ == 0 ? slow.future : Future.value(Right([fresh])),
      );
      final first = cubit.load();
      await cubit.showChanged(usdRegister.id);
      slow.complete(Right([usdConfig]));
      await first;
      expect(cubit.state.registers, [fresh]);
    });

    test('un refus ou une panne ne se replie jamais sur la photo', () async {
      for (final failure in refusals) {
        when(() => registers.list()).thenAnswer((_) async => Left(failure));
        await cubit.load();
        expect(cubit.state.status, CashRegistersStatus.failure);
        expect(cubit.state.failure, failure);
      }
      verifyNever(() => snapshots.registers());
    });
  });
}
