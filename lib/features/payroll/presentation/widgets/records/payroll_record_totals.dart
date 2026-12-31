import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/agent/payroll_agent_totals_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_section_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cumuls de l'année civile : brut et perçu mois par mois, puis les
/// totaux. Un seul graphique par devise.
class PayrollRecordTotals extends StatelessWidget {
  final PayrollAgentSituation situation;
  final PayrollPaymentLedger ledger;

  const PayrollRecordTotals({
    super.key,
    required this.situation,
    required this.ledger,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PayrollSectionCard(
      icon: Icons.grid_view_rounded,
      title: l10n.payrollAgentTotalsTitle(situation.year),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          for (final total in situation.totals) ...[
            _bars(l10n, total.currency),
            _legend(l10n),
          ],
          PayrollAgentTotalsRows(totals: situation.totals),
        ],
      ),
    );
  }

  Widget _bars(AppLocalizations l10n, String currency) {
    final months = [
      for (final month in situation.months.reversed)
        if (month.isFrozen &&
            month.line.currency == currency &&
            month.month.startsWith('${situation.year}-'))
          month,
    ];
    final top = months.fold(
      1,
      (max, m) => m.line.grossInCents > max ? m.line.grossInCents : max,
    );
    Widget bar(int cents, Color color) => Container(
      width: AppSpacing.sm,
      height: AppDimensions.payrollTotalsBars * (cents / top).clamp(0.02, 1.0),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: AppRadius.sm),
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final month in months)
          Expanded(
            child: Semantics(
              label:
                  '${PayrollLabels.monthShort(l10n, month.month)} : '
                  '${l10n.payrollRecordGross} '
                  '${PayrollLabels.money(month.line.grossInCents, currency)}, '
                  '${l10n.payrollRecordPerceived} '
                  '${PayrollLabels.money(_paid(month), currency)}',
              excludeSemantics: true,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: AppSpacing.xs / 2,
                    children: [
                      bar(month.line.grossInCents, _gross),
                      bar(_paid(month), AppColors.vertSavane),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  FittedBox(
                    child: Text(
                      PayrollLabels.monthShort(l10n, month.month),
                      style: AppTypography.labelSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  static const Color _gross = AppColors.borderStrong;

  int _paid(PayrollAgentMonth month) =>
      month.isLegacy ? month.line.netInCents : ledger.paidOf(month.line);

  Widget _legend(AppLocalizations l10n) => Wrap(
    spacing: AppSpacing.md,
    children: [
      for (final (color, label) in [
        (_gross, l10n.payrollRecordGross),
        (AppColors.vertSavane, l10n.payrollRecordPerceived),
      ])
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Container(
              width: AppSpacing.sm,
              height: AppSpacing.sm,
              color: color,
            ),
            Text(label, style: AppTypography.bodySmall),
          ],
        ),
    ],
  );
}
