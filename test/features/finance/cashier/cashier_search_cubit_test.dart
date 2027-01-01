import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_query.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_repository.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/bloc/cashier_search_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/bloc/cashier_search_state.dart';

import 'cashier_fixtures.dart';

class _Repo implements CashierRepository {
  Either<Failure, CashierSnapshot> next;
  int loads = 0;
  DateTime? askedDay;
  _Repo(this.next);

  @override
  Future<Either<Failure, CashierSnapshot>> load(
    String academicYearId, {
    required DateTime schoolToday,
  }) async {
    loads++;
    askedDay = schoolToday;
    return next;
  }
}

void main() {
  final snapshot = CashierSnapshot(
    students: [s('1', 'BANZA', 'Josué'), s('2', 'KABONGO', 'Serge')],
    receiptsToday: 3,
    collectedToday: MoneyBag.empty,
  );

  test(
    'lit l’année au jour de l’école, puis cycles prêts, liste vide',
    () async {
      final repo = _Repo(Right(snapshot));
      final cubit = CashierSearchCubit(
        repo,
        schoolToday: () => DateTime(2026, 9, 5),
      );
      await cubit.load('ay');
      expect(repo.askedDay, DateTime(2026, 9, 5));
      expect(cubit.state.status, CashierLoadStatus.ready);
      expect(cubit.state.cycles.single.levels.single.studentCount, 2);
      expect(cubit.state.matches, isEmpty);
    },
  );

  test('une question se répond sans relire la base', () async {
    final repo = _Repo(Right(snapshot));
    final cubit = CashierSearchCubit(repo, schoolToday: DateTime.now);
    await cubit.load('ay');
    cubit.apply(const CashierQuery(text: 'kab'));
    expect(cubit.state.matches.map((r) => r.studentId), ['2']);
    expect(repo.loads, 1);
  });

  test('relire garde la question', () async {
    final repo = _Repo(Right(snapshot));
    final cubit = CashierSearchCubit(repo, schoolToday: DateTime.now);
    await cubit.load('ay');
    cubit.apply(const CashierQuery(levelId: 'l1'));
    await cubit.refresh();
    expect(cubit.state.query, const CashierQuery(levelId: 'l1'));
    expect(cubit.state.matches, hasLength(2));
  });

  test('échec de lecture : état d’erreur', () async {
    final cubit = CashierSearchCubit(
      _Repo(const Left(StorageFailure('x'))),
      schoolToday: DateTime.now,
    );
    await cubit.load('ay');
    expect(cubit.state.status, CashierLoadStatus.failure);
  });
}
