import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_receipts.dart';
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_payment_choice.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_advance_payment.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_declaration_draft.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_draft.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_message.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_register_host.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_writes.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_snapshot_source.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_day.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/bloc/expense_register_v2_state.dart';

/// Le Registre v2 : une lecture locale, puis chaque période, filtre ou page
/// se répond en mémoire. Les écritures passent par le cubit des gestes.
class ExpenseRegisterV2Cubit extends Cubit<ExpenseRegisterV2State>
    implements ExpenseRegisterHost {
  final ExpenseSnapshotSource _source;
  final ExpenseWrites _writes;
  final ExpenseRegisterMemory _memory;
  final DateTime Function() _today;
  void Function()? _unwatch;

  /// [today] : le jour de l'école, pas celui de la tablette.
  ExpenseRegisterV2Cubit({
    required ExpenseSnapshotSource source,
    required ExpenseRegisterMemory memory,
    required ExpenseWrites writes,
    required DateTime Function() today,
  }) : _source = source,
       _memory = memory,
       _writes = writes,
       _today = today,
       super(
         ExpenseRegisterV2State.initial(
           period: memory.period,
           today: today(),
           handoff: memory.takeHandoff(),
         ),
       );

  @override
  ExpenseRegisterSnapshot get snapshot => state.snapshot;

  Future<void> load() async {
    emit(
      state.copyWith(status: ExpenseRegisterStatus.loading, clearFailure: true),
    );
    final result = await _source.read();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(status: ExpenseRegisterStatus.failure, failure: failure),
      ),
      _emitReady,
    );
    _unwatch ??= _source.watch(() => unawaited(refresh()));
  }

  /// Relecture silencieuse : un échec garde l'écran tel quel.
  @override
  Future<void> refresh() async {
    if (isClosed) return;
    final result = await _source.read();
    if (isClosed) return;
    result.fold((_) {}, _emitReady);
  }

  /// La page de l'adresse : une liste vide n'en a qu'une, elle attend.
  int? _wantedPage;

  void _emitReady(ExpenseRegisterSnapshot snapshot) {
    emit(
      state.copyWith(
        status: ExpenseRegisterStatus.ready,
        snapshot: snapshot,
        today: _today(),
        page: _wantedPage,
        clearFailure: true,
      ),
    );
    _wantedPage = null;
  }

  /// « Nouvelle demande » demandée depuis le Tableau de bord, une fois.
  bool takeNewRequest() => _memory.takeNewRequest();

  /// Choisir une période retire la pastille du renvoi (I1) ; « toutes dates »
  /// n'est pas retenue : elle n'appartient qu'au renvoi.
  void setPeriod(ExpenseRegisterPeriod period) {
    if (period.scope != ExpenseRegisterScope.all) _memory.period = period;
    emit(
      state.copyWith(
        period: period,
        today: _today(),
        clearOrigin: true,
        resetPage: true,
      ),
    );
  }

  void setFilter(ExpenseRegisterFilter filter) {
    if (filter == state.filter) return;
    emit(state.copyWith(filter: filter, resetPage: true));
  }

  void toggleTile(ExpenseTile tile) => setFilter(state.filter.toggleTile(tile));

  /// « Tout effacer » : filtres et pastille du renvoi. Sans renvoi, « toutes
  /// dates » n'a plus lieu d'être.
  void clearFilters() {
    if (state.origin != null ||
        state.period.scope == ExpenseRegisterScope.all) {
      emit(
        state.copyWith(
          filter: ExpenseRegisterFilter.none,
          period: _memory.period,
          clearOrigin: true,
          resetPage: true,
        ),
      );
      return;
    }
    setFilter(ExpenseRegisterFilter.none);
  }

  /// La croix de la pastille : la période de la session revient.
  void clearOrigin() => emit(
    state.copyWith(period: _memory.period, clearOrigin: true, resetPage: true),
  );

  void setPage(int page) => emit(state.copyWith(page: page));

  void toggleDay(ExpenseRegisterDay day) {
    final key = ExpenseDay.format(day.day);
    final next = {...state.toggledDays};
    if (!next.remove(key)) next.add(key);
    emit(state.copyWith(toggledDays: next));
  }

  /// Une dépense vient de bouger : sa page et son jour s'ouvrent, sinon son
  /// éclat ne se verrait pas.
  void reveal(String expenseId) {
    for (var page = 0; page < state.view.pageCount; page++) {
      for (final day in state.view.pageOf(page)) {
        if (!day.expenses.any((e) => e.id == expenseId)) continue;
        if (page != state.page) setPage(page);
        if (!state.isOpen(day)) toggleDay(day);
        return;
      }
    }
  }

  /// « Tout déplier » / « Tout replier », sur les jours de la page.
  void toggleAll() {
    final close = state.everyDayOpen;
    final byDefault = state.filter.hasText || state.origin?.ids != null;
    emit(
      state.copyWith(
        allOpen: !close,
        toggledDays: close && byDefault
            ? {for (final d in state.view.days) ExpenseDay.format(d.day)}
            : const {},
      ),
    );
  }

  /// L'état tel que l'adresse le dit (lien, F5, Précédent).
  void applyAddress(
    ExpenseRegisterPeriod period,
    ExpenseRegisterFilter filter,
    int page,
  ) {
    if (period == state.period &&
        filter == state.filter &&
        page == state.page) {
      return;
    }
    if (state.status != ExpenseRegisterStatus.ready) _wantedPage = page;
    if (period.scope != ExpenseRegisterScope.all) _memory.period = period;
    final same = period == state.period && filter == state.filter;
    emit(
      state.copyWith(
        period: period,
        filter: filter,
        page: page,
        clearOrigin: period != state.period,
        toggledDays: same ? null : const {},
        allOpen: same ? null : false,
      ),
    );
  }

  // ── Écritures : la base d'abord, la relecture ensuite ─────────────────

  @override
  Future<Either<Failure, Expense>> save(ExpenseDraft draft) =>
      _thenRefresh(_writes.save(draft));

  @override
  Future<Either<Failure, Expense>> declare(ExpenseDeclarationDraft draft) =>
      _thenRefresh(_writes.declare(draft));

  @override
  Future<Either<Failure, Unit>> applyGesture(
    Expense expense,
    ExpenseGesture gesture, {
    String note = '',
    String? actorName,
    ExpenseAdvancePayment? advancePayment,
    ExpensePaymentChoice? payment,
  }) => _thenRefresh(
    _writes.gesture(
      expense,
      gesture,
      note: note,
      actorName: actorName,
      advancePayment: advancePayment,
      payment: payment,
    ),
  );

  @override
  Future<void> conclude(
    String expenseId,
    ExpenseGesture gesture,
    ExpenseReceipt receipt,
  ) => refresh();

  @override
  Future<Either<Failure, Unit>> withdraw(Expense expense) =>
      _thenRefresh(_writes.withdraw(expense));

  @override
  Future<Either<Failure, Unit>> restore(Expense expense) =>
      _thenRefresh(_writes.restore(expense));

  @override
  Future<Either<Failure, List<ExpenseMessage>>> thread(String expenseId) =>
      _writes.thread(expenseId);

  Future<T> _thenRefresh<T>(Future<T> write) async {
    final result = await write;
    await refresh();
    return result;
  }

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}
