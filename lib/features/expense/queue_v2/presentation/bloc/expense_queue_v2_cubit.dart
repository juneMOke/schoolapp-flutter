import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_advance_payment.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_declaration_draft.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_draft.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_message.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_payment_choice.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_register_host.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_snapshot_source.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_writes.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_day.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_view.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/bloc/expense_queue_v2_state.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';

export 'expense_queue_v2_state.dart';

/// Validations v2 : la file lue sur la tablette. Une ligne tranchée glisse
/// d'abord, la file se met à jour ensuite (A4).
class ExpenseQueueV2Cubit extends Cubit<ExpenseQueueV2State>
    implements ExpenseRegisterHost {
  final ExpenseSnapshotSource _source;
  final ExpenseWrites _writes;
  final ExpenseRegisterMemory _memory;
  final DateTime Function() _today;
  void Function()? _unwatch;

  /// « Réduire les animations » : la ligne disparaît tout de suite.
  bool animates = true;

  ExpenseQueueV2Cubit({
    required ExpenseSnapshotSource source,
    required ExpenseWrites writes,
    required ExpenseRegisterMemory memory,
    required DateTime Function() today,
  }) : _source = source,
       _writes = writes,
       _memory = memory,
       _today = today,
       super(
         ExpenseQueueV2State.initial(
           today: today(),
           question: ExpenseQueueQuestion(
             tab: memory.visaTab
                 ? ExpenseQueueTab.visa
                 : ExpenseQueueTab.requests,
           ),
         ),
       );

  /// Le temps qu'une ligne tranchée met à partir, repli compris.
  static final Duration leaveTime = AppMotion.rowLeave + AppMotion.standard;

  @override
  ExpenseRegisterSnapshot get snapshot => state.snapshot;

  Future<void> load() async {
    emit(
      state.copyWith(status: ExpenseQueueV2Status.loading, clearFailure: true),
    );
    final result = await _source.read();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(status: ExpenseQueueV2Status.failure, failure: failure),
      ),
      _emitReady,
    );
    _unwatch ??= _source.watch(() => unawaited(refresh()));
  }

  /// Relecture silencieuse. Pendant qu'une ligne part, elle attend : celle du
  /// geste suit de toute façon.
  @override
  Future<void> refresh() async {
    if (isClosed || state.leaving.isNotEmpty) return;
    final result = await _source.read();
    if (isClosed || state.leaving.isNotEmpty) return;
    result.fold((_) {}, _emitReady);
  }

  void _emitReady(ExpenseRegisterSnapshot snapshot) => emit(
    state.copyWith(
      status: ExpenseQueueV2Status.ready,
      snapshot: snapshot,
      today: _today(),
      clearFailure: true,
    ),
  );

  // ── Lecture ───────────────────────────────────────────────────────────

  void ask(ExpenseQueueQuestion question, {int page = 0}) {
    _memory.visaTab = question.tab == ExpenseQueueTab.visa;
    if (question == state.question && page == state.page) return;
    emit(
      state.copyWith(
        question: question,
        page: page,
        openDays: const {},
        selection: question.tab == state.question.tab ? null : const {},
      ),
    );
  }

  void setTab(ExpenseQueueTab tab) =>
      ask(state.question.copyWith(tab: tab, recent: false));

  void setSort(ExpenseQueueV2Sort sort) =>
      ask(state.question.copyWith(sort: sort));

  void setVisa(ExpenseVisaList visa, {bool recent = false}) =>
      ask(state.question.copyWith(visa: visa, recent: recent));

  void setPage(int page) => emit(state.copyWith(page: page));

  void toggleDay(ExpenseQueueV2Day day) => emit(
    state.copyWith(
      openDays: {
        ...state.openDays,
        ExpenseDay.format(day.day): !state.isOpen(day),
      },
    ),
  );

  void toggleAllDays() {
    final open = !state.everyDayOpen;
    emit(
      state.copyWith(
        openDays: {
          ...state.openDays,
          for (final d in state.days) ExpenseDay.format(d.day): open,
        },
      ),
    );
  }

  /// « Approuvées, à payer » : le Registre s'ouvre sur les mêmes lignes que
  /// la tuile, à ce jour (Q5).
  void handOffToPay(String label) => _memory.handOff(
    ExpenseRegisterHandoff(
      period: const ExpenseRegisterPeriod(ExpenseRegisterScope.all),
      filter: const ExpenseRegisterFilter(status: ExpenseStatus.approved),
      label: label,
    ),
  );

  // ── Sélection ─────────────────────────────────────────────────────────

  void toggleOne(String id) => _select({id}, !state.selection.contains(id));

  void toggleSelectedDay(ExpenseQueueV2Day day) =>
      _select({for (final e in day.expenses) e.id}, !state.isDaySelected(day));

  void toggleEvery() => _select({
    for (final e in state.view.pending.expenses) e.id,
  }, !state.allSelected);

  void clearSelection() => emit(state.copyWith(selection: const {}));

  void _select(Set<String> ids, bool on) => emit(
    state.copyWith(
      selection: on
          ? state.selection.union(ids)
          : state.selection.difference(ids),
    ),
  );

  // ── Écritures ─────────────────────────────────────────────────────────

  static bool _leaves(ExpenseGesture gesture) =>
      gesture.decides || gesture == ExpenseGesture.retract;

  @override
  Future<Either<Failure, Unit>> applyGesture(
    Expense expense,
    ExpenseGesture gesture, {
    String note = '',
    String? actorName,
    ExpenseAdvancePayment? advancePayment,
    ExpensePaymentChoice? payment,
  }) async {
    final result = await _writes.gesture(
      expense,
      gesture,
      note: note,
      actorName: actorName,
      advancePayment: advancePayment,
      payment: payment,
    );
    await _settle({
      if (result.isRight() && _leaves(gesture)) expense.id: gesture,
    });
    return result;
  }

  /// Un lot : un geste par demande, l'un après l'autre ; un échec n'arrête
  /// pas les autres. Rend les demandes écrites.
  Future<List<Expense>> applyBatch(
    List<Expense> expenses,
    ExpenseGesture gesture, {
    String note = '',
    String? actorName,
  }) async {
    final written = <Expense>[];
    for (final expense in expenses) {
      final result = await _writes.gesture(
        expense,
        gesture,
        note: note,
        actorName: actorName,
      );
      if (result.isRight()) written.add(expense);
    }
    await _settle({for (final e in written) e.id: gesture});
    return written;
  }

  /// Les lignes visibles glissent, puis la file se relit.
  Future<void> _settle(Map<String, ExpenseGesture> gone) async {
    if (isClosed) return;
    if (animates && gone.isNotEmpty) {
      emit(state.copyWith(leaving: {...state.leaving, ...gone}));
      await Future<void>.delayed(leaveTime);
      if (isClosed) return;
    }
    // La lecture d'abord : lever `leaving` avant ferait réapparaître la ligne.
    final result = await _source.read();
    if (isClosed) return;
    final leaving = {...state.leaving}
      ..removeWhere((id, _) => gone.containsKey(id));
    result.fold(
      (_) => emit(state.copyWith(leaving: leaving)),
      (snapshot) => emit(
        state.copyWith(snapshot: snapshot, today: _today(), leaving: leaving),
      ),
    );
  }

  Future<T> _thenRefresh<T>(Future<T> write) async {
    final result = await write;
    await _settle(const {});
    return result;
  }

  @override
  Future<Either<Failure, Expense>> save(ExpenseDraft draft) =>
      _thenRefresh(_writes.save(draft));

  @override
  Future<Either<Failure, Expense>> declare(ExpenseDeclarationDraft draft) =>
      _thenRefresh(_writes.declare(draft));

  @override
  Future<Either<Failure, Unit>> withdraw(Expense expense) =>
      _thenRefresh(_writes.withdraw(expense));

  @override
  Future<Either<Failure, Unit>> restore(Expense expense) =>
      _thenRefresh(_writes.restore(expense));

  @override
  Future<Either<Failure, List<ExpenseMessage>>> thread(String expenseId) =>
      _writes.thread(expenseId);

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}
