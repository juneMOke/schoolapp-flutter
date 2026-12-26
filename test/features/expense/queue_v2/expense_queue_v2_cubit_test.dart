import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_receipts.dart';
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
          if (e.id == expense.id)
            queueRequest(
              e.id,
              e.expenseDate.day,
              status: ExpenseStatus.approved,
            )
          else
            e,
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

  test('l’onglet choisi se retient, celui de l’adresse non', () async {
    final cubit = await open();
    cubit.setTab(ExpenseQueueTab.visa);
    expect(memory.visaTab, isTrue);
    // En partant, la page lit l'adresse nue de l'écran suivant.
    cubit.ask(const ExpenseQueueQuestion(), remember: false);
    expect(memory.visaTab, isTrue);
  });

  test('le premier jour est ouvert ; décidé, le suivant s’ouvre', () async {
    final cubit = await open();
    cubit.animates = false;
    final days = cubit.state.days;
    expect(cubit.state.isOpen(days[0]), isTrue);
    expect(cubit.state.isOpen(days[1]), isFalse);
    // Ouvert à la main, il le reste quand il devient le premier.
    cubit.toggleDay(days[1]);
    cubit.toggleSelectedDay(days[0]);
    final sent = await cubit.applyBatch(
      cubit.state.selected,
      ExpenseGesture.approve,
    );
    await cubit.concludeAll({
      for (final e in sent) e.id: ExpenseReceipt.accepted,
    }, ExpenseGesture.approve);
    expect(cubit.state.days.first.day, days[1].day);
    expect(cubit.state.isOpen(cubit.state.days.first), isTrue);
  });

  test('rien n’est annoncé avant la réponse du serveur', () async {
    final cubit = await open();
    final row = cubit.state.days.first.expenses.first;
    await cubit.applyGesture(row, ExpenseGesture.approve);
    // Écrite ici, sans réponse : la ligne s'éteint, sans un mot, et une
    // synchro qui tombe à ce moment ne l'enlève pas.
    expect(cubit.state.sending, {row.id});
    expect(cubit.state.leaving, isEmpty);
    await cubit.refresh();
    expect(cubit.state.view.pending.expenses, contains(row));
    final done = cubit.conclude(
      row.id,
      ExpenseGesture.approve,
      ExpenseReceipt.accepted,
    );
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.leaving, {row.id: ExpenseGesture.approve});
    await done;
    expect(cubit.state.leaving, isEmpty);
    expect(cubit.state.sending, isEmpty);
    expect(cubit.state.view.pending.expenses, isNot(contains(row)));
  });

  test(
    'refusée ou sans réponse, la ligne ne dit jamais « approuvée »',
    () async {
      for (final receipt in [ExpenseReceipt.refused, ExpenseReceipt.sending]) {
        final cubit = await open();
        final row = cubit.state.days.first.expenses.first;
        final words = <ExpenseGesture>[];
        final sub = cubit.stream.listen((s) => words.addAll(s.leaving.values));
        await cubit.applyGesture(row, ExpenseGesture.approve);
        await cubit.conclude(row.id, ExpenseGesture.approve, receipt);
        await sub.cancel();
        expect(words, isEmpty, reason: receipt.name);
        expect(cubit.state.sending, isEmpty);
      }
    },
  );

  test('un second appui sur le lot ne repose rien', () async {
    final cubit = await open();
    cubit.toggleEvery();
    final first = cubit.applyBatch(
      cubit.state.selected,
      ExpenseGesture.approve,
    );
    expect(cubit.state.selected, isEmpty);
    expect(await first, hasLength(4));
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
    await cubit.concludeAll({
      for (final e in written) e.id: ExpenseReceipt.accepted,
    }, ExpenseGesture.refuse);
    // La demande en échec reste, et reste cochée.
    expect(cubit.state.selected.map((e) => e.id), ['0419']);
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
