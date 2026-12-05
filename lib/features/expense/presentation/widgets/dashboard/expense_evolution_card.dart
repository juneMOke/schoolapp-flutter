import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/bar_chart_item.dart';
import 'package:school_app_flutter/core/components/charts/bar_chart_segment.dart';
import 'package:school_app_flutter/core/components/charts/chart_height.dart';
import 'package:school_app_flutter/core/components/charts/cycle_bar_chart.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_dashboard_tones.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_stats_text.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_card.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/dashboard/expense_section_head.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'évolution d'**une** devise (F53) : une barre par clé du serveur,
/// empilée — décaissé (terre cuite, au jour du paiement) sous engagé (ocre, à
/// la date de dépense). La clé d'aujourd'hui est mise en avant ; une clé
/// future reste à zéro.
class ExpenseEvolutionCard extends StatelessWidget {
  final ExpenseStatsCurrencyBlock block;

  /// Le grain annoncé par le serveur : `day`, `week` ou `month`.
  final String granularity;

  /// La granularité demandée, pour le sous-titre.
  final ExpenseGranularity period;
  final String periodDetail;

  const ExpenseEvolutionCard({
    super.key,
    required this.block,
    required this.granularity,
    required this.period,
    required this.periodDetail,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final points = block.series;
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
            icon: Icons.trending_up,
            title: '${l10n.expenseEvolutionTitle} · $currencyName',
            subtitle: switch (period) {
              ExpenseGranularity.schoolYear => l10n.expenseEvolutionByMonth(
                periodDetail,
              ),
              ExpenseGranularity.month => l10n.expenseEvolutionByDayOf(
                periodDetail,
              ),
              ExpenseGranularity.week => l10n.expenseEvolutionByDay(
                periodDetail,
              ),
              ExpenseGranularity.day => l10n.expenseEvolutionLastSevenDays(
                periodDetail,
              ),
            },
          ),
          if (points.isNotEmpty)
            LayoutBuilder(
              builder: (context, constraints) => SizedBox(
                height: ChartHeight.forWidth(
                  constraints.maxWidth,
                  min: AppDimensions.expenseChartHeight,
                ),
                child: Semantics(
                  container: true,
                  label: l10n.expenseEvolutionCurrencyA11y(
                    currencyName,
                    periodDetail,
                  ),
                  child: CycleBarChart(
                    items: [
                      for (final point in points)
                        BarChartItem.stacked(
                          label: _shows(points, point, constraints.maxWidth)
                              ? _label(l10n, point.key)
                              : '',
                          color: AppColors.terreCuite,
                          segments: [
                            BarChartSegment(
                              label: l10n.expenseLegendDisbursed,
                              value: point.disbursed / 100,
                              color: point.current
                                  ? AppColors.terreCuite
                                  : AppColors.terreCuiteMuted,
                            ),
                            BarChartSegment(
                              label: l10n.expenseLegendCommitted,
                              value: point.committed / 100,
                              color: AppColors.feeStatusPartial,
                            ),
                          ],
                        ),
                    ],
                    highlightedIndexes: {
                      for (var i = 0; i < points.length; i++)
                        if (points[i].current) i,
                    },
                    showValueLabels: points.length <= 10,
                    labelHighlightedBars: true,
                    showLeftAxis: false,
                    gridDivisions: 2,
                    verticalBottomLabels: points.length > 16,
                    valueLabelFormatter: (value) => ExpenseStatsText.compact(
                      (value * 100).round(),
                      block.currency,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppDimensions.spacingS),
          _Legend(l10n: l10n),
        ],
      ),
    );
  }

  /// Un libellé par barre tant qu'il tient ; au-delà, un sur `k` (et
  /// toujours celui d'aujourd'hui) — 31 jours sur un téléphone se
  /// chevaucheraient.
  static bool _shows(
    List<ExpenseStatsBucket> points,
    ExpenseStatsBucket point,
    double width,
  ) {
    if (point.current) return true;
    final room = (width / AppDimensions.expenseChartLabelMinWidth).floor();
    if (room <= 0 || points.length <= room) return true;
    final step = (points.length / room).ceil();
    return points.indexOf(point) % step == 0;
  }

  /// `AAAA-MM` → mois court ; `AAAA-MM-JJ` → jour du mois (mois, tranche) ou
  /// jour de la semaine (semaine, journée).
  String _label(AppLocalizations l10n, String key) {
    final parsed = DateTime.tryParse(key.length == 7 ? '$key-01' : key);
    if (parsed == null) return key;
    if (granularity == 'month') {
      return l10n.expenseMonthShort(parsed.month.toString());
    }
    return period == ExpenseGranularity.week || period == ExpenseGranularity.day
        ? l10n.expenseWeekdayShort(parsed.weekday.toString())
        : '${parsed.day}';
  }
}

class _Legend extends StatelessWidget {
  final AppLocalizations l10n;

  const _Legend({required this.l10n});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppDimensions.spacingM,
    runSpacing: AppDimensions.spacingXS,
    children: [
      _swatch(AppColors.terreCuite, l10n.expenseLegendDisbursed),
      _swatch(AppColors.feeStatusPartial, l10n.expenseLegendCommitted),
    ],
  );

  static Widget _swatch(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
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
      const SizedBox(width: AppDimensions.spacingXS),
      Text(
        label,
        style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
      ),
    ],
  );
}
