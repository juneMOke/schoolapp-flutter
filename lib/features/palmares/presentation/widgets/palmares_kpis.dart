import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_stats.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/stats/palmares_kpi_cards.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/stats/palmares_mini_distribution.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre chiffres de la classe sur la portée choisie, en graphiques : la
/// moyenne et la réussite en anneaux, l'effectif en barres, la répartition
/// en histogramme. Quatre de front sur un poste, deux puis un en dessous.
class PalmaresKpis extends StatelessWidget {
  final PalmaresStats stats;

  const PalmaresKpis({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ranked = stats.ranked.length;
    final average = stats.average;
    final cards = <Widget>[
      PalmaresRingCard(
        value: (average ?? 0) / 100,
        color: AppColors.terreCuite,
        center: average == null
            ? PalmaresFormat.dash
            : l10n.palmaresPercentValue(PalmaresFormat.percent(average)),
        label: l10n.palmaresKpiAverage,
        lines: [
          (l10n.palmaresKpiAverageOf(ranked), AppColors.textSecondary),
          (palmaresSpread(l10n, stats), AppColors.textSecondary),
        ],
      ),
      PalmaresRingCard(
        value: ranked == 0 ? 0 : stats.passed / ranked,
        color: AppColors.vertSavane,
        center: l10n.palmaresKpiPassedValue(stats.passed, ranked),
        label: l10n.palmaresKpiPassed,
        lines: [
          (l10n.palmaresKpiPassedIn(stats.passed), AppColors.vertSavane),
          (
            l10n.palmaresKpiPassedFailed(ranked - stats.passed),
            AppColors.terreCuiteDark,
          ),
        ],
      ),
      PalmaresEffectifCard(stats: stats),
      PalmaresMiniDistribution(stats: stats),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final minWidth = AppDimensions.palmaresKpiMinWidth * scale;
        const gap = AppSpacing.md;
        final columns = ((constraints.maxWidth + gap) / (minWidth + gap))
            .floor()
            .clamp(1, cards.length);
        // Quatre, deux ou un de front : jamais trois et un seul en dessous.
        final perRow = columns >= 4 ? 4 : (columns >= 2 ? 2 : 1);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var start = 0; start < cards.length; start += perRow) ...[
              if (start > 0) const SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = start; i < start + perRow; i++) ...[
                      if (i > start) const SizedBox(width: gap),
                      Expanded(child: cards[i]),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
