import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/actions/payment_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_reason_popin.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_reattach_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'argent déjà remis : rattacher un versement refusé, le retirer s'il n'est
/// pas sorti, ou annuler un versement revenu.
extension PaymentRegularize on PaymentActions {
  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  String _money(PayrollDisbursement paid) =>
      '${cubit.state.nameOf(paid.staffMemberId)} · '
      '${MoneyFormat.format(paid.amount)}';

  /// Les paiements en vigueur qui paient ce mois (ou cet arriéré) à cet agent.
  List<PayrollPaymentEntry> candidatesFor(PayrollRefusedMoney money) {
    final paid = money.disbursement;
    final manual = money.manual;
    return [
      for (final entry in cubit.state.overview.entries)
        if ((entry.payment?.status.isInForce ?? false) &&
            entry.currency == paid.amount.currency &&
            (entry
                    .line(paid.staffMemberId)
                    ?.line
                    ?.items
                    .any(
                      (item) => manual == null
                          ? item.source == PayrollItemSource.payroll &&
                                item.key == paid.month
                          : item.source == PayrollItemSource.manual &&
                                item.key == manual.arrearId,
                    ) ??
                false))
          entry,
    ];
  }

  Future<void> reattach(PayrollRefusedMoney money) async {
    final payment = await PaymentReattachPopin.show(
      context,
      PaymentReattachPopin(
        money: _money(money.disbursement),
        candidates: candidatesFor(money),
      ),
    );
    if (payment == null || !context.mounted) return;
    await write(
      () => cubit.commands.reattach(paymentContext, payment, {
        money.disbursement.id,
      }),
      done: _l10n.payrollPaymentsReattached,
    );
  }

  Future<void> remove(PayrollRefusedMoney money) => _cancel(
    money,
    title: _l10n.payrollPaymentsRemoveTitle,
    body: _l10n.payrollPaymentsRemoveHint,
    confirm: _l10n.payrollPaymentsRemove,
    done: _l10n.payrollPaymentsRemoved,
  );

  Future<void> cancelPayout(PayrollDisbursement paid) {
    final manual = cubit.state.book.manualDisbursements
        .where((m) => m.disbursement.id == paid.id)
        .firstOrNull;
    return _cancel(
      PayrollRefusedMoney(paid, manual),
      title: _l10n.payrollPaymentsAgentCancelPayout,
      body: _l10n.payrollPaymentsAgentCancelHint,
      confirm: _l10n.payrollPaymentsAgentCancelPayout,
      done: _l10n.payrollPaymentsPayoutCancelled,
    );
  }

  Future<void> _cancel(
    PayrollRefusedMoney money, {
    required String title,
    required String body,
    required String confirm,
    required String done,
  }) async {
    final reason = await PaymentReasonPopin.show(
      context,
      PaymentReasonPopin(
        overtitle: title,
        title: _money(money.disbursement),
        body: body,
        field: _l10n.payrollPaymentsReasonField,
        confirm: confirm,
        icon: Icons.undo_rounded,
        danger: true,
      ),
    );
    if (reason == null || !context.mounted) return;
    await write(
      () => cubit.commands.cancelDisbursement(
        money.disbursement,
        reason,
        manual: money.manual,
      ),
      done: done,
    );
  }
}
