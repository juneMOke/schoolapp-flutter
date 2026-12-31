import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_question.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_view.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_batch.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/bloc/salaries_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_money_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_read_use_cases.dart';

export 'salaries_state.dart';

/// Ce qu'un lot a donné : ceux qui sont payés, ceux qui ne le sont pas.
typedef SalaryBatchOutcome = ({
  List<SalaryAgent> paid,
  List<SalaryAgent> failed,
});

/// Dépenses ▸ Dépenses salariales : la Paie de la tablette, vue de la caisse.
/// Lecture locale, versements en file d'envoi.
class SalariesCubit extends Cubit<SalariesState> {
  final LoadPayrollUseCase _load;
  final LoadPayrollPaymentsUseCase? _payments;
  final DisbursePayrollUseCase _disburse;
  final ResourceSyncSignals _signals;
  final ExpenseRegisterMemory _memory;
  final IdGenerator _ids;
  final DateTime Function() _now;
  void Function()? _unwatch;
  PayrollPaymentBook _book = PayrollPaymentBook.empty;

  /// Un lot part en une fois : deux appuis ne paient pas deux fois.
  bool _paying = false;

  SalariesCubit({
    required LoadPayrollUseCase load,
    LoadPayrollPaymentsUseCase? payments,
    required DisbursePayrollUseCase disburse,
    required ResourceSyncSignals signals,
    required ExpenseRegisterMemory memory,
    required IdGenerator ids,
    DateTime Function() now = DateTime.now,
  }) : _load = load,
       _payments = payments,
       _disburse = disburse,
       _signals = signals,
       _memory = memory,
       _ids = ids,
       _now = now,
       super(SalariesState.initial(_dayOf(now()), memory.salaries));

  static DateTime _dayOf(DateTime at) => DateTime(at.year, at.month, at.day);

  Future<void> load() async {
    emit(state.copyWith(status: SalariesStatus.loading, failure: () => null));
    _unwatch ??= _signals.watch(() => unawaited(refresh()));
    await _read(loading: true);
    if (!isClosed) unawaited(_signals.pull());
  }

  /// Relecture silencieuse : un échec garde l'écran.
  Future<void> refresh() => _read(loading: false);

  Future<void> syncAndRefresh() async {
    await _signals.pull();
    await refresh();
  }

  Future<void> _read({required bool loading, Set<String>? lit}) async {
    final result = await _load();
    // Une lecture manquée laisse les paiements d'avant.
    final payments = await _payments?.call();
    if (isClosed) return;
    _book = payments?.getOrElse(() => _book) ?? _book;
    result.fold(
      (failure) {
        if (!loading) return;
        emit(
          state.copyWith(
            status: SalariesStatus.failure,
            failure: () => failure,
          ),
        );
      },
      (snapshot) => emit(
        state.copyWith(
          status: SalariesStatus.ready,
          failure: () => null,
          snapshot: snapshot,
          view: SalariesView.of(snapshot, _dayOf(_now()), book: _book),
          lit: lit,
        ),
      ),
    );
  }

  // ── Lecture ───────────────────────────────────────────────────────────

  /// [remember] : un geste se retient ; ce que dit l'adresse, non. En quittant
  /// la page, l'adresse nue rendrait sinon l'onglet par défaut.
  void ask(SalariesQuestion question, {bool remember = true}) {
    if (remember) _memory.salaries = question.copyWith(search: '');
    if (question != state.question) emit(state.copyWith(question: question));
  }

  void setTab(SalariesTab tab) => ask(state.question.copyWith(tab: tab));

  void setPeriod(ExpenseRegisterPeriod period) =>
      ask(state.question.copyWith(period: period));

  void setMode(PayoutMode? mode) =>
      ask(state.question.copyWith(mode: () => mode));

  void setKind(SalaryFlowKind? kind) =>
      ask(state.question.copyWith(kind: () => kind));

  void setSearch(String search) => ask(state.question.copyWith(search: search));

  void clearFilters() => ask(
    state.question.copyWith(mode: () => null, kind: () => null, search: ''),
  );

  /// Une tuile de mode : le mois en cours, dans ce mode ; la même tuile une
  /// seconde fois rend tous les modes.
  void toggleMonthMode(PayoutMode? mode) => ask(
    state.question.copyWith(
      period: ExpenseRegisterPeriod.initial,
      mode: () => state.question.mode == mode ? null : mode,
    ),
  );

  // ── Versements ────────────────────────────────────────────────────────

  /// Verse à un agent. La règle du reste est rejugée ici et au dépôt. L'écran
  /// ne bouge qu'à [settle], une fois le tampon passé.
  Future<Either<Failure, Unit>> pay(
    SalaryOrder order,
    PayrollDisbursementDraft draft,
  ) => _disburse(order.view, draft);

  /// Relit après un versement et éclaire ceux qui viennent d'être payés.
  Future<void> settle(Set<String> paid) => _read(loading: false, lit: paid);

  /// Verse un lot : un versement par agent, la même référence, le même lot.
  /// Un échec n'arrête pas les autres.
  Future<SalaryBatchOutcome> payBatch(
    SalaryBatch batch,
    String reference,
  ) async {
    final paid = <SalaryAgent>[];
    final failed = <SalaryAgent>[];
    if (_paying) return (paid: paid, failed: failed);
    _paying = true;
    try {
      final drafts = batch.drafts(reference: reference, batchId: _ids.newId());
      for (final (i, draft) in drafts.indexed) {
        final result = await _disburse(batch.order.view, draft);
        (result.isRight() ? paid : failed).add(batch.ready[i]);
      }
    } finally {
      _paying = false;
    }
    return (paid: paid, failed: failed);
  }

  /// L'éclat est passé.
  void unlight() {
    if (!isClosed && state.lit.isNotEmpty) emit(state.copyWith(lit: const {}));
  }

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}
