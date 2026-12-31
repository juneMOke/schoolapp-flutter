import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_dashboard_reading.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_cells.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'école doit à un agent, mois par mois (R15).
class PayrollDebtPopin extends StatelessWidget {
  final PayrollDebt debt;
  final String? jobTitle;
  final VoidCallback onSettle;

  const PayrollDebtPopin({
    super.key,
    required this.debt,
    required this.jobTitle,
    required this.onSettle,
  });

  static Future<void> show(BuildContext context, PayrollDebtPopin popin) =>
      showKubaPopin<void>(context, popin);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      width: AppDimensions.payrollTbPopin,
      overtitle: l10n.payrollTbDebtHead(
        {for (final month in debt.months) month.month}.length,
      ),
      title: debt.fullName,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          _total(l10n),
          Semantics(
            header: true,
            child: Text(
              l10n.payrollTbByMonth,
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _months(context, l10n),
          Text(
            l10n.payrollTbDebtNote,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.payrollClose,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
        KubaButton(
          label: l10n.payrollTbSettleLink,
          icon: Icons.arrow_forward_rounded,
          onPressed: () {
            Navigator.of(context).pop();
            onSettle();
          },
        ),
      ],
    );
  }

  Widget _total(AppLocalizations l10n) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.finDashPointRedSoft,
      borderRadius: AppRadius.brLg,
      border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
    ),
    child: Row(
      spacing: AppSpacing.md,
      children: [
        Container(
          width: AppDimensions.payrollTbTileIcon,
          height: AppDimensions.payrollTbTileIcon,
          decoration: const BoxDecoration(
            color: AppColors.error,
            borderRadius: AppRadius.brMd,
          ),
          child: const Icon(
            Icons.schedule_rounded,
            color: AppColors.textOnDark,
            size: AppSpacing.xl,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.payrollTbDebtTotal,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.presenceMarkAbsentInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                PayrollLabels.money(debt.cents, debt.currency),
                style: AppTypography.titleLarge.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        if (jobTitle case final job?)
          Flexible(
            child: Text(
              job,
              textAlign: TextAlign.end,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
      ],
    ),
  );

  Widget _months(BuildContext context, AppLocalizations l10n) {
    final top = debt.months.fold(0, (m, e) => e.cents > m ? e.cents : m);
    final narrow = PayrollWindow.isNarrow(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (final (index, month) in debt.months.indexed) ...[
            if (index > 0) const Divider(height: 1, color: AppColors.border),
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  spacing: AppSpacing.md,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.xs / 2,
                        children: [
                          Text(
                            PayrollDashboardLabels.monthTitle(
                              context,
                              month.month,
                            ),
                            style: AppTypography.finance.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (month.nature case final nature?)
                            Text(
                              PayrollDashboardLabels.nature(l10n, nature),
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textMutedAa,
                              ),
                            ),
                          if (month.prioritized)
                            PayrollDashPill(
                              label: l10n.payrollTbPriority,
                              ink: AppColors.textOnDark,
                              soft: AppColors.terreCuite,
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: narrow ? 1 : 3,
                      child: DashBar(
                        value: PayrollDashboardReading.percentOf(
                          month.cents,
                          top,
                        ),
                        color: AppColors.error,
                      ),
                    ),
                    PayrollDashTable.figure(
                      PayrollLabels.money(month.cents, debt.currency),
                      color: AppColors.error,
                      strong: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
