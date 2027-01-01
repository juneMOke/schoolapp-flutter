import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_gauge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La jauge d'un remboursement : « 40 % · retenu 40 $ », « reste 60 $ ».
class PayrollAdvanceRepayment extends StatelessWidget {
  final SalaryAdvance advance;

  const PayrollAdvanceRepayment({super.key, required this.advance});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final amount = advance.amount.amountInCents;
    final left = advance.remainingInCents;
    final part = amount <= 0 ? 0.0 : ((amount - left) / amount).clamp(0.0, 1.0);
    String money(int cents) =>
        PayrollLabels.money(cents, advance.amount.currency);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        PayrollGauge(
          value: part,
          color: advance.isSettled
              ? AppColors.vertSavane
              : AppColors.gestureWarn,
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.sm,
          children: [
            Text(
              l10n.payrollLoansWithheld(
                (part * 100).floor(),
                money(amount - left),
              ),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              l10n.payrollLoansLeft(money(left)),
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
