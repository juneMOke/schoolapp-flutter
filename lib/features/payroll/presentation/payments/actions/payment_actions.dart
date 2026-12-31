import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/capture/document_capture_policy.dart';
import 'package:school_app_flutter/core/components/capture/document_capture_flow.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_cash_forecast.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payout_plan.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_local_write.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/actions/payment_documents.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/actions/payment_payslips.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payment_outcome.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_access.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_gestures.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_compare_popin.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_confirm_popin.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_disburse_popin.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_flag_popin.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_reason_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

/// Les gestes sur un paiement, de la fenêtre à l'annonce. RH · Paie et les
/// Dépenses passent par ici : mêmes règles, mêmes fenêtres, même envoi.
class PaymentActions {
  final BuildContext context;
  final PayrollPaymentsCubit cubit;

  const PaymentActions(this.context, this.cubit);

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  PaymentDocuments get documents => PaymentDocuments(context, cubit);

  PaymentPayslips get payslips => PaymentPayslips(context, cubit);

  /// L'économe a lu les retenues refusées du mois : elles disparaissent.
  Future<void> dismissRefusedDeductions(PayrollMonthView view) async {
    final deductions = cubit.month.deductions;
    if (deductions == null) return;
    for (final entry in view.deductionIssues.refused) {
      final notice = await deductions.dismiss(view.month, entry);
      if (notice == null) continue;
      if (context.mounted) {
        AppSnackBar.showError(context, _l10n.payrollPaymentsFailed);
      }
      break;
    }
    if (!cubit.isClosed) await cubit.refresh();
  }

  PayrollPaymentContext get paymentContext => cubit.state.contextFor(
    PaymentAccess.of(context),
    online: context.read<NetworkStatusCubit>().state,
  );

  /// Ce que l'on peut faire de [entry].
  PaymentGestures gesturesOf(PayrollPaymentEntry entry) {
    final payment = entry.payment;
    final rules = paymentContext;
    return PaymentGestures(
      gate: (action) => payment == null
          ? PayrollActionGate.notApplicable
          : cubit.state.sending.contains(payment.id)
          ? PayrollActionGate.busy
          : rules.gate(action, payment, month: payment.month),
      run: (action) => run(entry.id, action),
    );
  }

  /// Le paiement est relu au moment du geste : il a pu bouger depuis que
  /// l'écran l'a montré.
  Future<void> run(String entryId, PayrollPaymentAction action) async {
    final entry = cubit.state.overview.entry(entryId);
    final payment = entry?.payment;
    if (entry == null || payment == null) return;
    switch (action) {
      case PayrollPaymentAction.saveDraft || PayrollPaymentAction.declare:
        _edit(payment);
      case PayrollPaymentAction.submit:
        await _gesture(payment, PayrollPaymentGestureKind.submit);
      case PayrollPaymentAction.withdraw:
        await _gesture(payment, PayrollPaymentGestureKind.withdraw);
      case PayrollPaymentAction.approve:
        await _gesture(payment, PayrollPaymentGestureKind.approve);
      case PayrollPaymentAction.reviewConform:
        await _gesture(payment, PayrollPaymentGestureKind.reviewConform);
      case PayrollPaymentAction.correct:
        final outcome = await _gesture(
          payment,
          PayrollPaymentGestureKind.correct,
        );
        if (outcome.isWritten && context.mounted) _edit(payment);
      case PayrollPaymentAction.reject:
        await _reject(payment);
      case PayrollPaymentAction.close:
        await _close(entry, payment);
      case PayrollPaymentAction.delete:
        await _delete(payment);
      case PayrollPaymentAction.reviewFlag:
        await _flag(payment);
      case PayrollPaymentAction.cancelDeclaration:
        await _cancelDeclaration(entry, payment);
      case PayrollPaymentAction.disburse:
        await disburse(entry, payment);
      case PayrollPaymentAction.addProof:
        await _addProof(payment);
      case PayrollPaymentAction.read:
        cubit.openPayment(entryId);
    }
  }

  void _edit(PayrollPayment payment) => cubit.openAssistant(
    PayrollAssistantRequest(
      payment.kind == PayrollPaymentKind.arrears
          ? PayrollAssistant.arrears
          : PayrollAssistant.salaries,
      month: payment.month,
      paymentId: payment.id,
    ),
  );

  String _reference(PayrollPayment payment) =>
      payment.reference ?? _l10n.payrollPaymentsNumberPending;

  Future<PayrollPaymentOutcome> _gesture(
    PayrollPayment payment,
    PayrollPaymentGestureKind kind, {
    String? reason,
    String? flagReasonCode,
  }) => write(
    () => cubit.commands.gesture(
      paymentContext,
      payment,
      kind,
      reason: reason,
      flagReasonCode: flagReasonCode,
    ),
    done: PayrollPaymentLabels.done(_l10n, kind),
    paymentId: payment.id,
  );

  /// Exécute un geste, prévient la file d'envoi, et dit ce qui s'est passé.
  Future<PayrollPaymentOutcome> write(
    Future<PayrollPaymentOutcome> Function() gesture, {
    required String done,
    String? paymentId,
  }) async {
    final outcome = await cubit.perform(() {
      final result = gesture();
      if (context.mounted) notifyPayrollLocalWrite(context);
      return result;
    }, paymentId: paymentId);
    if (!context.mounted) return outcome;
    if (outcome.isWritten) notifyPayrollLocalWrite(context);
    announce(outcome, done);
    return outcome;
  }

  void announce(PayrollPaymentOutcome outcome, String done) {
    final problem = PayrollPaymentLabels.problem(
      _l10n,
      outcome,
      cubit.state.nameOf,
    );
    if (problem != null) {
      AppSnackBar.showError(context, problem);
    } else if (outcome.kind == PayrollOutcomeKind.sending) {
      AppSnackBar.showInfo(context, _l10n.payrollPaymentsSendingNotice);
    } else {
      AppSnackBar.showSuccess(context, done);
    }
  }

  // ── Gestes à fenêtre ──────────────────────────────────────────────────

  Future<void> _reject(PayrollPayment payment) async {
    final reason = await PaymentReasonPopin.show(
      context,
      PaymentReasonPopin(
        overtitle: _l10n.payrollPaymentsRejectTitle,
        title: _reference(payment),
        field: _l10n.payrollPaymentsRejectReason,
        hint: _l10n.payrollPaymentsRejectHint,
        confirm: _l10n.payrollPaymentsActionReject,
        icon: Icons.cancel_outlined,
      ),
    );
    if (reason == null || !context.mounted) return;
    await _gesture(payment, PayrollPaymentGestureKind.reject, reason: reason);
  }

  Future<void> _close(PayrollPaymentEntry entry, PayrollPayment payment) async {
    final reason = await PaymentReasonPopin.show(
      context,
      PaymentReasonPopin(
        overtitle: _l10n.payrollPaymentsCloseTitle,
        title: _reference(payment),
        body: _l10n.payrollPaymentsCloseBody(
          PayrollPaymentLabels.money(entry.remainingInCents, entry.currency),
        ),
        field: _l10n.payrollPaymentsCloseReason,
        hint: _l10n.payrollPaymentsCloseHint,
        confirm: _l10n.payrollPaymentsActionClose,
        icon: Icons.task_alt_outlined,
      ),
    );
    if (reason == null || !context.mounted) return;
    // Les versements encore ici partent d'abord (contrat §1.3).
    await write(
      () async {
        await cubit.flush();
        return cubit.commands.gesture(
          paymentContext,
          payment,
          PayrollPaymentGestureKind.close,
          reason: reason,
        );
      },
      done: _l10n.payrollPaymentsDoneClosed,
      paymentId: payment.id,
    );
  }

  Future<void> _delete(PayrollPayment payment) async {
    final yes = await PaymentConfirmPopin.show(
      context,
      PaymentConfirmPopin(
        overtitle: _reference(payment),
        title: _l10n.payrollPaymentsDeleteTitle,
        effects: [(Icons.info_outline, _l10n.payrollPaymentsDeleteBody)],
        confirm: _l10n.payrollPaymentsActionDelete,
        icon: Icons.delete_outline_rounded,
      ),
    );
    if (!yes || !context.mounted) return;
    final outcome = await _gesture(payment, PayrollPaymentGestureKind.delete);
    if (outcome.isWritten) cubit.closePayment();
  }

  Future<void> _flag(PayrollPayment payment) async {
    final choice = await PaymentFlagPopin.show(
      context,
      PaymentFlagPopin(
        reference: _reference(payment),
        reasons: cubit.state.settings.activeFlagReasons,
        code: payment.flag?.code,
        note: payment.flag?.note,
      ),
    );
    if (choice == null || !context.mounted) return;
    await _gesture(
      payment,
      PayrollPaymentGestureKind.reviewFlag,
      reason: choice.note,
      flagReasonCode: choice.code,
    );
  }

  Future<void> _cancelDeclaration(
    PayrollPaymentEntry entry,
    PayrollPayment payment,
  ) async {
    final paid = entry.paidInCents;
    final yes = await PaymentConfirmPopin.show(
      context,
      PaymentConfirmPopin(
        overtitle: _l10n.payrollPaymentsActionCancelDeclaration,
        title: _reference(payment),
        effects: [
          (
            Icons.undo_rounded,
            paid == 0
                ? _l10n.payrollPaymentsCancelEffectNone
                : _l10n.payrollPaymentsCancelEffectPaid(
                    PayrollPaymentLabels.money(paid, entry.currency),
                  ),
          ),
          if (paid > 0)
            (
              Icons.account_balance_wallet_outlined,
              _l10n.payrollPaymentsCancelEffectCash,
            ),
          (Icons.schedule_rounded, _l10n.payrollPaymentsCancelEffectDue),
          if (payment.month != null)
            (Icons.lock_outline, _l10n.payrollPaymentsCancelEffectLocked),
        ],
        confirm: _l10n.payrollPaymentsActionCancelDeclaration,
        icon: Icons.undo_rounded,
      ),
    );
    if (!yes || !context.mounted) return;
    await _gesture(payment, PayrollPaymentGestureKind.cancelDeclaration);
  }

  Future<void> _addProof(PayrollPayment payment) async {
    final document = await getIt<DocumentCaptureFlow>().run(
      context,
      title: _l10n.payrollPaymentsProofAddTitle,
      policy: DocumentCapturePolicy.expenseAttachment,
    );
    if (document == null || !context.mounted) return;
    await write(
      () => cubit.commands.addProof(paymentContext, payment, document),
      done: _l10n.payrollPaymentsProofAdded,
      paymentId: payment.id,
    );
  }

  /// Le refus « les montants ont changé » : comparer, synchroniser, revoir.
  Future<void> compare(PayrollPayment payment) async {
    final gesture = PaymentComparePopin.staleOf(payment);
    if (gesture == null) return;
    final sync = await PaymentComparePopin.show(
      context,
      PaymentComparePopin(
        payment: payment,
        gesture: gesture,
        nameOf: cubit.state.nameOf,
      ),
    );
    if (!sync) return;
    await cubit.syncAndRefresh();
    if (!context.mounted) return;
    final fresh = cubit.state.overview.entry(payment.id)?.payment;
    if (fresh != null && fresh.status == PayrollPaymentStatus.draft) {
      _edit(fresh);
    }
  }

  // ── Verser ────────────────────────────────────────────────────────────

  Future<void> disburse(
    PayrollPaymentEntry entry,
    PayrollPayment payment,
  ) async {
    final online = context.read<NetworkStatusCubit>().state;
    await PaymentDisbursePopin.show(
      context,
      PaymentDisbursePopin(
        entry: entry,
        snapshot: cubit.state.snapshot,
        nameOf: cubit.state.nameOf,
        cashInCents: PayrollCashForecast.ofEntry(
          cubit.state.ledger,
          entry,
          balanceInCents: cubit.state.cash[entry.currency],
        ).availableInCents,
        onSave: (plan) => savePayouts(payment.id, plan),
        sheetButton: hasCashLeft(entry)
            ? KubaButton(
                label: _l10n.payrollPaymentsActionSheet,
                icon: Icons.print_outlined,
                tone: KubaButtonTone.outline,
                onPressed: online
                    ? () => documents.signatureSheet(entry)
                    : null,
              )
            : null,
      ),
    );
  }

  /// Quelqu'un attend encore ses espèces : la feuille d'émargement a un sens.
  bool hasCashLeft(PayrollPaymentEntry entry) => entry.lines.any(
    (line) =>
        line.remainingInCents > 0 &&
        (line.line?.plannedMode ??
                PayrollPayoutRow.modeOf(
                  cubit.state.snapshot,
                  line.staffMemberId,
                )) ==
            PayoutMode.cash,
  );

  /// Un versement par agent coché. Le premier refus n'arrête pas les autres :
  /// chaque versement est de l'argent déjà remis.
  Future<PaymentPayoutResult> savePayouts(
    String paymentId,
    PayrollPayoutPlan plan,
  ) async {
    final saved = <String>{};
    String? problem;
    final batches = {
      for (final mode in PayoutMode.values)
        if (mode != PayoutMode.cash && plan.isCommon(mode))
          mode: const Uuid().v4(),
    };
    final outcome = await cubit.perform(() async {
      final payment = cubit.state.overview.entry(paymentId)?.payment;
      if (payment == null) return const PayrollPaymentOutcome.done();
      for (final row in plan.checked) {
        final result = await cubit.commands.disburse(
          paymentContext,
          payment,
          row.staffMemberId,
          plan.payoutOf(row, batchId: batches[row.mode]),
        );
        if (result.isWritten) {
          saved.add(row.staffMemberId);
        } else if (context.mounted) {
          problem ??= PayrollPaymentLabels.problem(
            _l10n,
            result,
            cubit.state.nameOf,
          );
        }
      }
      return const PayrollPaymentOutcome.done();
    }, paymentId: paymentId);
    if (saved.isNotEmpty && context.mounted) notifyPayrollLocalWrite(context);
    if (!outcome.isWritten && context.mounted) {
      problem ??= PayrollPaymentLabels.problem(
        _l10n,
        outcome,
        cubit.state.nameOf,
      );
    }
    return (saved: saved, problem: problem);
  }
}
