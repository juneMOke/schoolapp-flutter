import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_cash_balance.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_overview.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_question.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_read_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_commands.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payment_commands.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payment_outcome.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_state.dart';

export 'payroll_payments_state.dart';

/// RH · Paie ▸ Paiements : lecture locale des salaires et des paiements,
/// gestes en file d'envoi. Relit la tablette après un geste, ou quand un pull
/// ou un envoi la périme.
class PayrollPaymentsCubit extends Cubit<PayrollPaymentsState> {
  final LoadPayrollUseCase _load;
  final LoadPayrollPaymentsUseCase _payments;
  final ResourceSyncSignals _signals;
  final ExpenseCashBalance? _balance;
  final DateTime Function() _now;

  final PayrollPaymentCommands commands;

  /// Les gestes du mois : rouvrir, état de paie, recueil, éléments variables.
  final PayrollCommands month;
  void Function()? _unwatch;

  PayrollPaymentsCubit({
    required LoadPayrollUseCase load,
    required LoadPayrollPaymentsUseCase payments,
    required ResourceSyncSignals signals,
    required this.commands,
    required this.month,
    ExpenseCashBalance? balance,
    DateTime Function() now = DateTime.now,
  }) : _load = load,
       _payments = payments,
       _signals = signals,
       _balance = balance,
       _now = now,
       super(
         PayrollPaymentsState(
           load: PayrollPaymentsLoad.loading,
           today: SchoolDayCalendar.dayOf(now()),
         ),
       );

  Future<void> load() async {
    emit(
      state.copyWith(load: PayrollPaymentsLoad.loading, failure: () => null),
    );
    _unwatch ??= _signals.watch(() => unawaited(refresh()));
    await _read(loading: true);
    if (!isClosed) unawaited(_signals.pull());
  }

  /// Relecture silencieuse : jamais de squelette, un échec garde l'écran.
  Future<void> refresh() => _read(loading: false);

  Future<void> syncAndRefresh() async {
    await _signals.pull();
    await refresh();
  }

  Future<void> _read({required bool loading}) async {
    final salaries = await _load();
    final payments = await _payments();
    if (isClosed) return;
    final failure =
        salaries.fold((f) => f, (_) => null) ??
        payments.fold((f) => f, (_) => null);
    if (failure != null) {
      if (loading) {
        emit(
          state.copyWith(
            load: PayrollPaymentsLoad.failure,
            failure: () => failure,
          ),
        );
      }
      return;
    }
    final snapshot = salaries.getOrElse(() => state.snapshot);
    final book = payments.getOrElse(() => PayrollPaymentBook.empty);
    final next = state.copyWith(
      load: PayrollPaymentsLoad.ready,
      failure: () => null,
      snapshot: snapshot,
      book: book,
      overview: PayrollPaymentsOverview.of(
        PayrollPaymentLedger(snapshot, book),
      ),
      today: SchoolDayCalendar.dayOf(_now()),
    );
    emit(next.copyWith(monthView: () => _monthOf(next)));
  }

  static PayrollMonthView? _monthOf(PayrollPaymentsState state) {
    final month = state.question.month;
    return month == null
        ? null
        : PayrollLedger.monthView(state.snapshot, month, book: state.book);
  }

  /// Le solde des caisses d'espèces, en ligne et sous `treasury.read` ; une
  /// lecture manquée vaut « inconnu ».
  Future<void> readCash({required bool allowed}) async {
    final balance = _balance;
    if (!allowed || balance == null) {
      if (state.cash.isNotEmpty) emit(state.copyWith(cash: const {}));
      return;
    }
    final cash = <String, int>{};
    for (final currency in const [CurrencyCode.usd, CurrencyCode.cdf]) {
      final cents = await balance.of(currency);
      if (cents != null) cash[currency] = cents;
    }
    if (!isClosed) emit(state.copyWith(cash: cash));
  }

  // ── Lecture ───────────────────────────────────────────────────────────

  void ask(PayrollPaymentsQuestion question) {
    if (question == state.question) return;
    final next = state.copyWith(question: question);
    emit(
      question.month == state.question.month
          ? next
          : next.copyWith(monthView: () => _monthOf(next)),
    );
  }

  void setMonth(String? month) =>
      ask(state.question.copyWith(month: () => month));

  void setSearch(String search) => ask(state.question.copyWith(search: search));

  /// Une tuile pose son filtre ; la même une seconde fois le retire (R2).
  void toggleTile({
    PayrollPaymentsStatus status = PayrollPaymentsStatus.all,
    PayrollReviewStatus? review,
  }) {
    final question = state.question;
    final posed = question.status == status && question.review == review;
    ask(
      PayrollPaymentsQuestion(
        month: posed ? question.month : null,
        status: posed ? PayrollPaymentsStatus.all : status,
        circuit: posed || review == null
            ? null
            : PayrollCircuitKind.declaration,
        review: posed ? null : review,
      ),
    );
  }

  void openPayment(String id) => emit(state.copyWith(openId: () => id));

  void closePayment() {
    if (state.openId != null) emit(state.copyWith(openId: () => null));
  }

  void openAssistant(PayrollAssistantRequest request) =>
      emit(state.copyWith(assistant: () => request));

  void closeAssistant() {
    if (state.assistant != null) emit(state.copyWith(assistant: () => null));
  }

  /// L'état lu dans l'adresse (F5, lien, Précédent) ; la recherche n'y est
  /// pas, elle se garde.
  void applyLocation(
    PayrollPaymentsQuestion question, {
    String? openId,
    PayrollAssistantRequest? assistant,
  }) {
    ask(question.copyWith(search: state.question.search));
    emit(state.copyWith(openId: () => openId, assistant: () => assistant));
  }

  // ── Gestes ────────────────────────────────────────────────────────────

  /// Exécute [gesture] sur [paymentId], relit, et éclaire la ligne. Deux
  /// appuis ne font qu'un geste.
  Future<PayrollPaymentOutcome> perform(
    Future<PayrollPaymentOutcome> Function() gesture, {
    String? paymentId,
  }) async {
    if (paymentId != null && state.sending.contains(paymentId)) {
      return const PayrollPaymentOutcome.sending();
    }
    if (paymentId != null) {
      emit(state.copyWith(sending: {...state.sending, paymentId}));
    }
    PayrollPaymentOutcome outcome;
    try {
      outcome = await gesture();
    } finally {
      if (!isClosed && paymentId != null) {
        emit(state.copyWith(sending: {...state.sending}..remove(paymentId)));
      }
    }
    if (isClosed) return outcome;
    await refresh();
    if (isClosed) return outcome;
    outcome = _explained(outcome, paymentId);
    if (outcome.isWritten && paymentId != null) {
      emit(state.copyWith(lit: () => paymentId));
    }
    return outcome;
  }

  /// Le refus du serveur, lu sur le geste relu.
  PayrollPaymentOutcome _explained(
    PayrollPaymentOutcome outcome,
    String? paymentId,
  ) {
    if (outcome.kind != PayrollOutcomeKind.refused ||
        outcome.rule != null ||
        outcome.payrollRule != null) {
      return outcome;
    }
    for (final payment in state.book.payments) {
      for (final gesture in payment.gestures) {
        if (gesture.id == outcome.id) {
          return PayrollPaymentOutcome(
            PayrollOutcomeKind.refused,
            code: gesture.syncErrorCode ?? '',
            staffMemberIds: gesture.refusal?.staffMemberIds ?? const {},
            id: payment.id,
          );
        }
      }
    }
    return outcome;
  }

  /// Les versements encore ici partent avant de clore (contrat §1.3).
  Future<void> flush() => _signals.flush();

  void unlight() {
    if (!isClosed && state.lit != null) emit(state.copyWith(lit: () => null));
  }

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}
