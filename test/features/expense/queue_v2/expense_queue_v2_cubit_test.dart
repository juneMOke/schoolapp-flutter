import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/usecases/expense_write_use_cases.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_snapshot_source.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_writes.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_view.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/bloc/expense_queue_v2_cubit.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';

import 'queue_v2_fixtures.dart';

class _Source extends Mock implements ExpenseSnapshotSource {}

class _Writes extends Mock implements ExpenseWrites {}

class _Gesture extends Mock implements ApplyExpenseGestureUseCase {}

void main() {
  late _Source source;
  late _Writes writes;
  late _Gesture gesture;
  late ExpenseRegisterMemory memory;
  late ExpenseRegisterSnapshot stored;
  late Set<String> refused;
  late List<(String, String)> sent;

  setUpAll(() {
    registerFallbackValue(queueRequest('x', 1));
    registerFallbackValue(ExpenseGesture.approve);
  });

  setUp(() {
    source = _Source();
    writes = _Writes();
    gesture = _Gesture();
    when(() => writes.gesture).thenReturn(gesture);
    memory = ExpenseRegisterMemory();
    stored = queueDemo();
    refused = {};
    sent = [];
    when(() => source.watch(any())).thenReturn(() {});
    when(() => source.read()).thenAnswer((_) async => Right(stored));
    when(
      () => gesture(
        any(),
        any(),
        note: any(named: 'note'),
        actorName: any(named: 'actorName'),
        advancePayment: any(named: 'advancePayment'),
        payment: any(named: 'payment'),
      ),
    ).thenAnswer((call) async {
      final expense = call.positionalArguments.first as Expense;
      if (refused.contains(expense.id)) return const Left(ConflictFailure());
      sent.add((expense.id, call.namedArguments[#note] as String));
      stored = queueSnapshot([
        for (final e in stored.expenses)
          if (e.id != expense.id) e,
      ]);
      return const Right(unit);
    });
  });

  Future<ExpenseQueueV2Cubit> open() async {
    final cubit = ExpenseQueueV2Cubit(
      source: source,
      writes: writes,
      memory: memory,
      today: () => queueToday,
    );
    addTearDown(cubit.close);
    await cubit.load();
    return cubit;
  }

  test('le premier jour est ouvert ; décidé, le suivant s’ouvre', () async {
    final cubit = await open();
    cubit.animates = false;
    final days = cubit.state.days;
    expect(cubit.state.isOpen(days[0]), isTrue);
    expect(cubit.state.isOpen(days[1]), isFalse);
    // Ouvert à la main, il le reste quand il devient le premier.
    cubit.toggleDay(days[1]);
    cubit.toggleSelectedDay(days[0]);
    await cubit.applyBatch(cubit.state.selected, ExpenseGesture.approve);
    expect(cubit.state.days.first.day, days[1].day);
    expect(cubit.state.isOpen(cubit.state.days.first), isTrue);
  });

  test('une ligne tranchée part avant que la file ne change', () async {
    final cubit = await open();
    final row = cubit.state.days.first.expenses.first;
    final done = cubit.applyGesture(row, ExpenseGesture.approve);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.leaving, {row.id: ExpenseGesture.approve});
    // Une synchro qui tombe à ce moment n'enlève pas la ligne d'un coup.
    await cubit.refresh();
    expect(cubit.state.view.pending.expenses, contains(row));
    await done;
    expect(cubit.state.leaving, isEmpty);
    expect(cubit.state.view.pending.expenses, isNot(contains(row)));
  });

  test('un geste refusé ne fait partir personne', () async {
    final cubit = await open();
    final row = cubit.state.days.first.expenses.first;
    refused = {row.id};
    final states = <Object>[];
    final sub = cubit.stream.listen((s) => states.add(s.leaving));
    final result = await cubit.applyGesture(row, ExpenseGesture.approve);
    await sub.cancel();
    expect(result.isLeft(), isTrue);
    expect(states.whereType<Map>().every((m) => m.isEmpty), isTrue);
    expect(cubit.state.view.pending.expenses, contains(row));
  });

  test('un lot : un geste par demande, un échec n’arrête rien', () async {
    final cubit = await open();
    cubit.animates = false;
    refused = {'0419'};
    cubit.toggleEvery();
    expect(cubit.state.allSelected, isTrue);
    final written = await cubit.applyBatch(
      cubit.state.selected,
      ExpenseGesture.refuse,
      note: 'Devis manquant',
    );
    expect(written.map((e) => e.id), ['0408', '0431', '0006']);
    expect(sent, [
      ('0408', 'Devis manquant'),
      ('0431', 'Devis manquant'),
      ('0006', 'Devis manquant'),
    ]);
    // La demande en échec reste, et reste cochée.
    expect(cubit.state.selection, {'0419'});
  });

  test('une demande qui n’attend plus se décoche seule', () async {
    final cubit = await open();
    cubit.toggleOne('0408');
    stored = queueSnapshot([
      queueRequest('0408', 13, status: ExpenseStatus.approved),
    ]);
    await cubit.refresh();
    expect(cubit.state.selection, isEmpty);
  });

  test('changer d’onglet décoche, et la session le retient', () async {
    final cubit = await open();
    cubit.toggleOne('0408');
    cubit.setTab(ExpenseQueueTab.visa);
    expect(cubit.state.selection, isEmpty);
    final again = await open();
    expect(again.state.question.tab, ExpenseQueueTab.visa);
  });

  test(
    '« Approuvées, à payer » ouvre le Registre sur toutes les dates',
    () async {
      final cubit = await open();
      cubit.handOffToPay('Approuvées, à payer');
      final handoff = memory.takeHandoff()!;
      expect(handoff.period.scope, ExpenseRegisterScope.all);
      expect(handoff.filter.status, ExpenseStatus.approved);
    },
  );
}
