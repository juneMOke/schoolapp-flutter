import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_read_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_commands.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_notice.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_sync_signals.dart';

/// La paie : lecture locale, livre du mois composé ici, filtres en mémoire,
/// gestes en file d'envoi. Relit la tablette après un geste, ou quand un pull
/// ou un flush la périme.
class PayrollCubit extends Cubit<PayrollState> {
  final LoadPayrollUseCase _load;

  /// Les paiements du circuit, qui retiennent la réouverture d'un mois ;
  /// `null` : aucun n'est connu.
  final LoadPayrollPaymentsUseCase? _payments;
  PayrollPaymentBook _book = PayrollPaymentBook.empty;
  final StaffSyncSignals _signals;
  final PayrollCommands commands;
  final DateTime Function() _now;
  void Function()? _unwatch;
  int _seq = 0;

  /// Une paie validée sans ses lignes figées se redescend — une fois par
  /// mois, pas à chaque relecture.
  final Set<String> _frozenPulls = {};

  /// Les mois ouverts à l'écran : la fiche d'un agent y garde le mois du
  /// livre d'où elle vient, même sans paie au serveur.
  final Set<String> _opened = {};

  PayrollCubit({
    required LoadPayrollUseCase load,
    required StaffSyncSignals signals,
    required this.commands,
    LoadPayrollPaymentsUseCase? payments,
    DateTime Function() now = DateTime.now,
  }) : _load = load,
       _payments = payments,
       _signals = signals,
       _now = now,
       super(PayrollState.initial(SchoolDayCalendar.dayOf(now())));

  Future<void> load() async {
    emit(state.copyWith(load: PayrollLoad.loading, clearFailure: true));
    _unwatch ??= _signals.watch(() => unawaited(refresh()));
    await _read(loading: true);
    if (isClosed) return;
    unawaited(_signals.pull());
  }

  /// Relecture silencieuse : jamais de squelette, un échec garde l'écran.
  Future<void> refresh() => _read(loading: false);

  /// Pousse la file d'envoi : un appel en ligne qui doit voir les dernières
  /// saisies (le bulletin provisoire, P8) part après.
  Future<void> flushOutbox() => _signals.flush();

  /// « Synchroniser puis revoir » : tire les flux, puis relit.
  Future<void> syncAndRefresh() async {
    await _signals.pull();
    await refresh();
  }

  Future<void> _read({required bool loading}) async {
    if (isClosed) return;
    final result = await _load();
    final payments = await _payments?.call();
    if (isClosed) return;
    payments?.fold((_) {}, (book) => _book = book);
    result.fold(
      (failure) {
        if (loading) {
          emit(state.copyWith(load: PayrollLoad.failure, failure: failure));
        }
      },
      (snapshot) {
        // Un mois lu dans l'adresse avant que la tablette ne soit lue n'a pas
        // pu être borné : il l'est ici, au premier contrat de l'école.
        final first = snapshot.firstMonth;
        final month = first != null && state.month.compareTo(first) < 0
            ? first
            : state.month;
        final view = PayrollLedger.monthView(snapshot, month, book: _book);
        final today = SchoolDayCalendar.dayOf(_now());
        emit(
          state.copyWith(
            load: PayrollLoad.ready,
            month: month,
            snapshot: snapshot,
            today: today,
            view: view,
            history: PayrollLedger.history(
              snapshot,
              today.substring(0, 7),
              opened: {..._opened, month},
              book: _book,
            ),
            clearFailure: true,
          ),
        );
        if (view.awaitingFrozenLines && _frozenPulls.add(view.month)) {
          unawaited(_signals.pull());
        }
      },
    );
  }

  // ── Navigation ────────────────────────────────────────────────────────

  /// Le mois précédent ou suivant ; jamais au-delà du mois en cours, ni
  /// avant le premier contrat de l'école.
  void stepMonth(int direction) {
    if (direction < 0 && !state.canStepBack) return;
    final month = PayrollMonth.add(state.month, direction);
    if (month.compareTo(state.currentMonth) > 0) return;
    _openMonth(month);
  }

  void goCurrentMonth() => _openMonth(state.currentMonth);

  /// Le mois d'une pastille ou de l'adresse (`?mois=`). Absent ou illisible :
  /// le mois en cours ; ramené entre le premier contrat et le mois en cours.
  void showMonth(String? month) {
    final current = state.currentMonth;
    final first = state.snapshot.firstMonth;
    var wanted = PayrollMonth.parse(month) ?? current;
    if (wanted.compareTo(current) > 0) wanted = current;
    if (first != null && wanted.compareTo(first) < 0) wanted = first;
    _openMonth(wanted);
  }

  /// Le mois et les filtres du livre lus dans l'adresse (F5, Précédent) :
  /// le mois d'abord — il remet le filtre de versement à « tous ».
  void applyLocation({
    String? month,
    StaffContractKind? contract,
    PayrollPayFilter payFilter = PayrollPayFilter.all,
  }) {
    showMonth(month);
    emit(state.copyWith(contractFilter: () => contract, payFilter: payFilter));
  }

  void _openMonth(String month) {
    if (month == state.month) return;
    final view = PayrollLedger.monthView(state.snapshot, month, book: _book);
    final known = state.history.any((v) => v.month == month);
    if (!known) _opened.add(month);
    emit(
      state.copyWith(
        month: month,
        view: view,
        history: known
            ? null
            : ([...state.history, view]
                ..sort((a, b) => b.month.compareTo(a.month))),
        payFilter: PayrollPayFilter.all,
      ),
    );
  }

  // ── Filtres ───────────────────────────────────────────────────────────

  void toggleContract(StaffContractKind? kind) => emit(
    state.copyWith(
      contractFilter: () => state.contractFilter == kind ? null : kind,
    ),
  );

  void setPayFilter(PayrollPayFilter filter) =>
      emit(state.copyWith(payFilter: filter));

  void setSearch(String text) {
    if (text != state.search) emit(state.copyWith(search: text));
  }

  void resetFilters() => emit(
    state.copyWith(
      contractFilter: () => null,
      payFilter: PayrollPayFilter.all,
      search: '',
    ),
  );

  void setAdvanceFilter(PayrollAdvanceFilter filter) =>
      emit(state.copyWith(advanceFilter: filter));

  // ── Gestes ────────────────────────────────────────────────────────────

  /// Annonce sans rien écrire.
  void announce(PayrollNotice notice) =>
      emit(state.copyWith(notice: notice.withSeq(++_seq)));

  /// Exécute un geste des [commands], relit la tablette et annonce l'issue.
  Future<void> perform(
    Future<PayrollNotice?> Function(PayrollCommands commands) gesture,
  ) async {
    final notice = await gesture(commands);
    if (isClosed) return;
    await refresh();
    if (isClosed || notice == null) return;
    emit(state.copyWith(notice: notice.withSeq(++_seq)));
  }

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}
