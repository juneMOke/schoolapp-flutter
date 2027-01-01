import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_rule_failure.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sur un mois choisi, ce que le livre du mois faisait (décision Q1) : rouvrir
/// le mois, son état de paie, le recueil de ses bulletins et leur envoi par
/// WhatsApp.
class PaymentsMonthTools extends StatelessWidget {
  final PayrollMonthView view;
  final bool canManage;
  final VoidCallback onReopen;
  final VoidCallback onStatement;
  final VoidCallback onPayslips;
  final VoidCallback onSendPayslips;

  const PaymentsMonthTools({
    super.key,
    required this.view,
    required this.canManage,
    required this.onReopen,
    required this.onStatement,
    required this.onPayslips,
    required this.onSendPayslips,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locked = view.phase.isLocked;
    final blocker = view.reopenBlocker;
    final month = PayrollPaymentLabels.monthTitle(context, view.month);
    final sending = view.phase.inFlight;
    return DecoratedBox(
      decoration: ResultsPanel.decoration(),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.md,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  month,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  sending
                      ? PayrollLabels.phase(l10n, view.phase)
                      : !locked
                      ? l10n.payrollPaymentsMonthOpen
                      : canManage && blocker != null
                      ? PayrollLabels.rule(l10n, blocker.rule, month: month)
                      : l10n.payrollPaymentsMonthLocked,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            if (locked)
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  if (canManage)
                    _button(
                      l10n.payrollPaymentsReopen,
                      Icons.lock_open_outlined,
                      blocker == null && !sending ? onReopen : null,
                    ),
                  _button(
                    l10n.payrollStatementPrint,
                    Icons.print_outlined,
                    onStatement,
                  ),
                  _button(
                    l10n.payrollPaymentsPayslips,
                    Icons.receipt_long_outlined,
                    onPayslips,
                  ),
                  _button(
                    l10n.payrollPaymentsSendPayslips,
                    Icons.chat_outlined,
                    onSendPayslips,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  static Widget _button(String label, IconData icon, VoidCallback? onPressed) =>
      KubaButton(
        label: label,
        icon: icon,
        tone: KubaButtonTone.outline,
        quietWhenDisabled: true,
        height: AppDimensions.minTouchTarget,
        onPressed: onPressed,
      );
}
