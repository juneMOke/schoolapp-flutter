import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_dashboard_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les encarts, en bas de page comme la maquette : posés seulement quand des
/// chiffres sont là et que la fenêtre n'est pas vide.
class FeesInsightsSection extends StatelessWidget {
  const FeesInsightsSection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<FeesDashboardCubit, FeesDashboardState>(
        buildWhen: (p, c) => p.dashboard != c.dashboard || p.status != c.status,
        builder: (context, state) {
          final dashboard = state.dashboard;
          if (state.status != FeesDashboardStatus.success ||
              dashboard == null ||
              dashboard.isEmpty) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(top: AppDimensions.spacingL),
            child: FeesInsights(dashboard: dashboard),
          );
        },
      );
}

/// Ce que les chiffres veulent dire, en phrases : le jour le plus fort et la
/// tendance, **une ligne par devise** — jamais une phrase qui mêlerait les
/// deux. Aucun bouton : rien ne se décide ici.
class FeesInsights extends StatelessWidget {
  final FeesDashboard dashboard;

  const FeesInsights({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final blocks = FeesLabels.inCurrencyOrder(
      dashboard.currencies,
      (b) => b.currency,
    );
    final best = [
      for (final block in blocks)
        if (block.bestBucket != null)
          l10n.feesInsightBestLine(
            FeesLabels.bucketPhrase(
              block.bestBucket!.key,
              dashboard.granularity,
              context,
            ),
            FeesLabels.money(block.bestBucket!.total, block.currency),
            block.bestBucket!.sharePercent,
            FeesLabels.currencyName(block.currency, l10n),
          ),
    ];
    final trends = [
      for (final block in blocks) ?_trendLine(block, context, l10n),
    ];
    if (best.isEmpty && trends.isEmpty) return const SizedBox.shrink();

    final cards = [
      if (best.isNotEmpty)
        _Insight(
          title: l10n.feesInsightBestTitle,
          icon: Icons.calendar_today_outlined,
          lines: best,
        ),
      if (trends.isNotEmpty)
        _Insight(
          title: l10n.feesInsightTrendTitle,
          icon: Icons.trending_up_rounded,
          lines: trends,
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const gutter = AppDimensions.spacingL;
        final sideBySide =
            cards.length > 1 &&
            constraints.maxWidth >= AppBreakpoints.sideBySideMin;
        final width = sideBySide
            ? (constraints.maxWidth - gutter) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: gutter,
          runSpacing: gutter,
          children: [
            for (final card in cards) SizedBox(width: width, child: card),
          ],
        );
      },
    );
  }

  static String? _trendLine(
    FeesCurrencyBlock block,
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final previous = block.trend.previous;
    final percent = block.trend.percent;
    final name = FeesLabels.currencyName(block.currency, l10n);
    if (percent == null || previous == null) {
      return switch (block.trend.unavailableReason) {
        FeesTrendUnavailableReason.previousPeriodEmpty when previous != null =>
          l10n.feesInsightTrendNothingBefore(
            name,
            FeesLabels.span(previous, context),
          ),
        _ => null,
      };
    }
    final compared = FeesLabels.span(previous, context);
    final before = FeesLabels.money(previous.total, block.currency);
    if (percent == 0) return l10n.feesInsightTrendFlat(name, compared, before);
    return percent > 0
        ? l10n.feesInsightTrendUp(name, '$percent', compared, before)
        : l10n.feesInsightTrendDown(name, '${percent.abs()}', compared, before);
  }
}

class _Insight extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<String> lines;

  const _Insight({
    required this.title,
    required this.icon,
    required this.lines,
  });

  @override
  Widget build(BuildContext context) => EteeloStatsCard(
    title: title,
    icon: icon,
    tone: AppColors.bleuArdoise,
    toneSurface: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          if (i > 0) const SizedBox(height: AppDimensions.spacingXS),
          Text(
            lines[i],
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ],
    ),
  );
}
