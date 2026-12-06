import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_dashboard_tones.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_stats_text.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_card.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_section_note.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_type_tag.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/dashboard/expense_section_head.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La part de « Divers » au-delà de laquelle l'écran alerte (DEP-08) : le
/// serveur sert la part, le seuil appartient à la tablette.
const int kExpenseMiscAlertPercent = 15;

/// Répartition par type d'**une** devise (F54) : un anneau et sa légende,
/// classée par le serveur. Toucher un poste ouvre le registre filtré sur lui
/// — la légende reprend le rôle de l'ancienne carte « 5 postes ».
class ExpenseBreakdownCard extends StatelessWidget {
  final ExpenseStatsCurrencyBlock block;
  final Map<String, ExpenseType> types;
  final ValueChanged<String> onOpenType;

  const ExpenseBreakdownCard({
    super.key,
    required this.block,
    required this.types,
    required this.onOpenType,
  });

  /// Au-delà, la légende d'un anneau se tronquerait en silence.
  static const int _legendRows = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shares = block.byType;
    final currencyName = ExpenseStatsText.currencyName(l10n, block.currency);
    return ExpenseCard(
      surfaceColor: ExpenseDashboardTones.fondMarque,
      borderColor: ExpenseDashboardTones.bordMarque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExpenseSectionHead(
            accent: ExpenseDashboardTones.accentMarque,
            accentSoft: ExpenseDashboardTones.accentSoftMarque,
            icon: Icons.donut_large_outlined,
            title: l10n.expenseJoin(l10n.expenseBreakdownTitle, currencyName),
            subtitle: l10n.expenseBreakdownTotalSubtitle,
          ),
          if (shares.isEmpty)
            ExpenseSectionNote(text: l10n.expenseBreakdownEmpty)
          else
            Wrap(
              spacing: AppDimensions.spacingL,
              runSpacing: AppDimensions.spacingM,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox.square(
                  dimension: AppDimensions.expenseDonutHeight,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 1,
                      centerSpaceRadius: AppDimensions.expenseDonutHeight / 3,
                      sections: [
                        for (final share in shares)
                          PieChartSectionData(
                            value: share.tally.amount.toDouble(),
                            color: ExpenseTypeColors.of(
                              types[share.typeId],
                            ).color,
                            title: '',
                            radius: AppDimensions.expenseDonutHeight / 8,
                          ),
                      ],
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppDimensions.expenseBreakdownLegendMaxWidth,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final share in shares.take(_legendRows))
                        _LegendRow(
                          label: ExpenseStatsText.typeLabel(l10n, share, types),
                          color: ExpenseTypeColors.of(
                            types[share.typeId],
                          ).color,
                          valueText: ExpenseStatsText.money(
                            share.tally.amount,
                            block.currency,
                          ),
                          percent: share.sharePercent,
                          onTap: () => onOpenType(share.typeId),
                        ),
                      if (shares.length > _legendRows)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            l10n.expenseBreakdownMore(
                              shares.length - _legendRows,
                            ),
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textMutedAa,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          if (block.miscSharePercent >= kExpenseMiscAlertPercent)
            ExpenseSectionNote(
              text: l10n.expenseMiscAlert(block.miscSharePercent),
            ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final String label;
  final Color color;
  final String valueText;
  final int percent;
  final VoidCallback onTap;

  const _LegendRow({
    required this.label,
    required this.color,
    required this.valueText,
    required this.percent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: l10n.expenseTopTypeA11y(label),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Row(
            children: [
              Container(
                width: AppDimensions.expenseLegendDotSize,
                height: AppDimensions.expenseLegendDotSize,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.expenseLegendDotRadius,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingS),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Text(valueText, style: AppTextStyles.moneyTabular),
              const SizedBox(width: AppDimensions.spacingS),
              Text(
                l10n.expensePercent(percent),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
