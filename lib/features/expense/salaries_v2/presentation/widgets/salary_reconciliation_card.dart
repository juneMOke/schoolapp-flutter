import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_card_edge.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_reconciliation.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le relevé d'un mois : brut, retenues, net, décaissé, et ce qui reste.
class SalaryReconciliationCard extends StatelessWidget {
  final SalaryReconciliation reconciliation;
  final VoidCallback onOpen;

  const SalaryReconciliationCard({
    super.key,
    required this.reconciliation,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final r = reconciliation;
    String money(int cents) => MoneyFormat.format(Money(cents, r.currency));
    String minus(int cents) =>
        cents == 0 ? l10n.expenseNoValue : '− ${money(cents)}';
    return Material(
      color: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.brMd,
        side: BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: CustomPaint(
          foregroundPainter: ExpenseCardEdge(
            color: SalaryStatusPill.inkOf(r.order.status),
            radius: AppRadius.brMd,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(
                      SalaryLabels.month(context, r.order.month),
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.financeInk,
                      ),
                    ),
                    if (r.isReconciled)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: AppDimensions.expenseStatusIconSizeSmall,
                            color: AppColors.feeStatusPaid,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            l10n.depSalRecDone,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.feeStatusPaid,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      )
                    else
                      SalaryStatusPill(status: r.order.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _line(l10n.depSalRecGross, money(r.grossInCents)),
                _line(
                  l10n.depSalRecAdvances,
                  minus(r.advancesInCents),
                  ink: r.advancesInCents == 0 ? null : AppColors.feeStatusDue,
                ),
                if (r.otherDeductionsInCents != 0)
                  _line(
                    l10n.depSalRecOther,
                    minus(r.otherDeductionsInCents),
                    ink: AppColors.feeStatusDue,
                  ),
                _line(
                  l10n.depSalRecNet,
                  money(r.netInCents),
                  ink: AppColors.financeInk,
                  strong: true,
                ),
                _line(
                  l10n.depSalRecPaid,
                  r.isValidated ? money(r.paidInCents) : l10n.expenseNoValue,
                ),
                if (r.remainingInCents > 0)
                  Container(
                    margin: const EdgeInsets.only(top: AppSpacing.sm),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.feeStatusPartialSoft,
                      borderRadius: AppRadius.brSm,
                    ),
                    child: Text(
                      l10n.depSalRecLeft(money(r.remainingInCents)),
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.feeStatusPartialInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (r.hasGap)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      l10n.depSalRecGap,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.feeStatusDue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(String label, String value, {Color? ink, bool strong = false}) {
    final style = AppTypography.bodySmall.copyWith(
      color: ink ?? AppColors.textSecondary,
      fontWeight: strong ? FontWeight.w700 : null,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: AppSpacing.sm),
          Text(value, style: style),
        ],
      ),
    );
  }
}
