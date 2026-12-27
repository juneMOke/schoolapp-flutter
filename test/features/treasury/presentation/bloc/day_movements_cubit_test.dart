import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_movement.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_day_repository.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/day_movements_cubit.dart';

import '../../treasury_fixtures.dart';

class _MockRepository extends Mock implements TreasuryDayRepository {}

void main() {
  late _MockRepository repo;

  setUp(() => repo = _MockRepository());

  void answer(Either<Failure, List<CashMovement>> result) => when(
    () => repo.movements(demoDay, registerId: usdRegister.id),
  ).thenAnswer((_) async => result);

  DayMovementsCubit cubitOf(MovementDirection direction) {
    final cubit = DayMovementsCubit(
      repo,
      date: demoDay,
      registerId: usdRegister.id,
      direction: direction,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test(
    'les lignes du sens demandé, et la question qui attend ailleurs',
    () async {
      answer(Right([afterClosurePayment]));
      final here = cubitOf(MovementDirection.inflow);
      await here.load();
      expect(here.state.items, [afterClosurePayment]);
      expect(here.state.awaitingHere, isTrue);
      expect(here.state.awaitingElsewhere, isFalse);

      final other = cubitOf(MovementDirection.outflow);
      await other.load();
      expect(other.state.items, isEmpty);
      expect(other.state.awaitingElsewhere, isTrue);
    },
  );

  test('une relecture qui échoue garde la liste à l’écran', () async {
    answer(Right([afterClosurePayment]));
    final cubit = cubitOf(MovementDirection.inflow);
    await cubit.load();
    answer(const Left(NetworkFailure()));
    await cubit.refresh();
    expect(cubit.state.status, DayMovementsStatus.ready);
    expect(cubit.state.items, [afterClosurePayment]);
  });

  test('un premier échec se dit, puis se relit', () async {
    answer(const Left(NetworkFailure()));
    final cubit = cubitOf(MovementDirection.inflow);
    await cubit.load();
    expect(cubit.state.failure, const NetworkFailure());
    answer(Right([afterClosurePayment]));
    await cubit.refresh();
    expect(cubit.state.status, DayMovementsStatus.ready);
  });
}
