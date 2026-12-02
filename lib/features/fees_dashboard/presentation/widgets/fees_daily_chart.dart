import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/core/components/charts/evolution_line_chart.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/components/charts/line_chart_point.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/currency_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_labels.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/finance_stats_empty_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La progression d'**une** devise, en courbe — au dessin des caisses de la
/// Trésorerie : carte blanche, en-tête séparé par un filet, le total en
/// grand, puis la courbe, **jours vides compris** (FRA-07) : retirer les
/// jours sans encaissement ferait paraître la série plus régulière qu'elle
/// n'est. Le jour courant est en relief.
class FeesDailyChart extends StatelessWidget {
  final FeesCurrencyBlock block;
  final String granularity;

  /// La période comptée est une journée : la courbe montre aussi les six
  /// jours précédents, et il faut le dire ; la tendance, qui compare la
  /// seule journée, ne s'affiche alors pas sous le total des sept.
  final bool dayWindow;

  const FeesDailyChart({
    super.key,
    required this.block,
    required this.granularity,
    required this.dayWindow,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currency = block.currency;
    final name = FeesLabels.currencyName(currency, l10n);
    final accent = CurrencyTones.accent(currency);
    final series = block.series;

    final Widget body;
    if (series.every((bucket) => bucket.total == 0)) {
      body = FinanceStatsEmptyState(
        message: l10n.feesDailyEmpty(name),
        hint: l10n.feesDailyEmptyHint,
        semanticLabel: l10n.feesDailyEmpty(name),
      );
    } else {
      final highest = series.fold<int>(0, (m, b) => b.total > m ? b.total : m);
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Band(block: block, accent: accent, withTrend: !dayWindow),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            container: true,
            label: l10n.feesDailyA11y(name),
            child: EvolutionLineChart(
              lineColor: accent,
              highlightColor: AppColors.terreCuite,
              leftAxisWidth: AppDimensions.feesChartLeftAxis,
              minY: 0,
              preventCurveOvershoot: true,
              maxY: FeesLabels.axisMax(highest),
              leftLabelFormatter: (cents) =>
                  FeesLabels.axisMoney(cents, currency),
              tooltipLabel: (index) {
                final bucket = series[index];
                return '${FeesLabels.bucketPhrase(bucket.key, granularity, context)}\n'
                    '${FeesLabels.money(bucket.total, currency)}';
              },
              points: [
                for (final bucket in series)
                  LineChartPoint(
                    label: FeesLabels.bucketLabel(bucket.key, granularity),
                    value: bucket.total.toDouble(),
                    isHighlighted: bucket.current,
                  ),
              ],
            ),
          ),
        ],
      );
    }

    return EteeloStatsCard(
      title: l10n.feesDailyTitle(name),
      subtitle: dayWindow ? l10n.feesDailyLastSevenDays : null,
      icon: Icons.show_chart_rounded,
      tone: accent,
      toneSurface: false,
      child: body,
    );
  }
}

/// Le total de la courbe, en grand et à la couleur de la devise, puis, quand
/// la courbe couvre exactement la période comptée, sa tendance.
class _Band extends StatelessWidget {
  final FeesCurrencyBlock block;
  final Color accent;
  final bool withTrend;

  const _Band({
    required this.block,
    required this.accent,
    required this.withTrend,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = block.series.fold<int>(0, (sum, b) => sum + b.total);
    final percent = withTrend ? block.trend.percent : null;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        Text(
          FeesLabels.money(total, block.currency),
          style: AppTypography.headlineMedium.copyWith(
            color: accent,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          l10n.feesDailyBandCaption,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (percent != null && percent != 0)
          EteeloTonePill(
            icon: percent > 0
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            label: FeesLabels.percent(percent, l10n),
            ink: percent > 0 ? AppColors.success : AppColors.error,
            soft: percent > 0
                ? AppColors.financeDetailSuccessSoft
                : AppColors.financeDetailDangerSoft,
          ),
      ],
    );
  }
}
