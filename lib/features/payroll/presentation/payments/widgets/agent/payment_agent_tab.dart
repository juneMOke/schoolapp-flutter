import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_agent_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/agent/payment_payout_list.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/agent/payment_split_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet « Ce paiement » : le montant, les versements, et le mois après ce
/// paiement.
class PaymentAgentTab extends StatelessWidget {
  final PayrollPaymentEntry entry;
  final PayrollAgentPayment payment;
  final PayrollPaymentBook book;
  final ValueChanged<PayrollDisbursement>? onCancel;

  const PaymentAgentTab({
    super.key,
    required this.entry,
    required this.payment,
    required this.book,
    this.onCancel,
  });

  String _money(int cents) => PayrollPaymentLabels.money(cents, entry.currency);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = payment.line;
    final amount = _card(l10n.payrollPaymentsAgentAmountTitle, [
      _row(
        entry.isPaid
            ? l10n.payrollPaymentsAgentReceived
            : l10n.payrollPaymentsColToPay,
        payment.thisInCents,
      ),
      if (!entry.isPaid && line.paidInCents > 0)
        _row(l10n.payrollPaymentsAgentToPayRow, line.remainingInCents),
      _row(
        l10n.payrollPaymentsAgentLeftRow,
        payment.leftInCents,
        ink: AppColors.gestureWarn,
      ),
    ]);
    final payouts = _card(l10n.payrollPaymentsAgentPayouts, [
      PaymentPayoutList(payouts: line.disbursements, onCancel: onCancel),
    ]);
    final items = line.line?.items ?? const [];
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (box.maxWidth < AppBreakpoints.dataTableCardsMax) ...[
            amount,
            payouts,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                Expanded(child: amount),
                Expanded(child: payouts),
              ],
            ),
          if (entry.month == null && items.isNotEmpty)
            _card(l10n.payrollPaymentsAgentItems, [
              for (final item in items)
                _row(
                  PayrollPaymentLabels.item(context, item, book),
                  item.amountInCents,
                ),
            ]),
          if (payment.month != null) _situation(context, l10n),
        ],
      ),
    );
  }

  Widget _situation(BuildContext context, AppLocalizations l10n) => _card(
    l10n.payrollPaymentsAgentSituation(
      PayrollPaymentLabels.month(context, entry.month!),
    ),
    [
      PaymentSplitBar(
        parts: [
          (payment.paidElsewhereInCents, AppColors.bleuArdoise),
          (payment.thisInCents, AppColors.vertSavane),
          (payment.stillDueInCents, AppColors.orDoux),
        ],
      ),
      _row(
        l10n.payrollPaymentsAgentPaidBefore,
        payment.paidElsewhereInCents,
        dot: AppColors.bleuArdoise,
      ),
      _row(
        l10n.payrollPaymentsAgentThisPayment,
        payment.thisInCents,
        dot: AppColors.vertSavane,
      ),
      _row(
        l10n.payrollPaymentsAgentStillDue,
        payment.stillDueInCents,
        dot: AppColors.orDoux,
      ),
      Text(
        l10n.payrollPaymentsAgentMonthNet(_money(payment.netInCents)),
        textAlign: TextAlign.end,
        style: AppTypography.labelLarge.copyWith(color: AppColors.financeInk),
      ),
    ],
  );

  Widget _card(String title, List<Widget> children) => KubaPopinCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(
          title,
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        ...children,
      ],
    ),
  );

  Widget _row(String label, int cents, {Color? ink, Color? dot}) => Row(
    children: [
      if (dot != null) ...[
        Icon(Icons.circle, size: AppSpacing.sm, color: dot),
        const SizedBox(width: AppSpacing.sm),
      ],
      Expanded(
        child: Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      Text(
        _money(cents),
        style: AppTypography.labelLarge.copyWith(
          color: ink ?? AppColors.financeInk,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
