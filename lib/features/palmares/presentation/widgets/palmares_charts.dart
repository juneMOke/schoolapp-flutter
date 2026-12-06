import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/core/components/charts/bar_chart_item.dart';
import 'package:school_app_flutter/core/components/charts/bar_chart_segment.dart';
import 'package:school_app_flutter/core/components/charts/chart_legend.dart';
import 'package:school_app_flutter/core/components/charts/cycle_bar_chart.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_stats.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les couleurs d'une note : sous la moitié des points, la terre cuite.
abstract final class PalmaresTones {
  static const pass = AppColors.bleuArdoise;
  static const below = AppColors.terreCuite;
  static const belowInk = AppColors.terreCuiteDark;
  static const belowSurface = AppColors.terreCuiteSoft;

  static bool isBelow(double? percent) =>
      percent != null && percent < PalmaresStats.passPercent;
}

/// « Les branches de la classe » : la moyenne de classe de chaque branche, en
/// pourcentage de ses points. Toucher une barre classe la grille par elle.
class PalmaresBranchesCard extends StatelessWidget {
  final PalmaresStats stats;
  final Map<String, String> codes;
  final String? sortedLigneId;
  final ValueChanged<String> onSort;

  const PalmaresBranchesCard({
    super.key,
    required this.stats,
    required this.codes,
    required this.sortedLigneId,
    required this.onSort,
  });

  /// L'axe monte au moins à 100 % : une classe faible ne remplit pas le cadre.
  static const _axisTop = 100.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final branches = stats.branches;
    final strength = stats.byStrength;
    final sorted = branches.indexWhere(
      (b) => b.branche.ligneId == sortedLigneId,
    );
    return EteeloStatsCard(
      title: l10n.palmaresBranchesTitle,
      subtitle: l10n.palmaresBranchesSubtitle,
      icon: Icons.bar_chart_rounded,
      tone: DashboardSense.attendu,
      toneStrength: DashboardTones.forceDe(DashboardSense.attendu),
      toneSurface: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CycleBarChart(
            items: [
              for (final b in branches)
                BarChartItem(
                  label: codes[b.branche.ligneId] ?? b.branche.libelleCourt,
                  value: b.averagePercent ?? 0,
                  color: PalmaresTones.isBelow(b.averagePercent)
                      ? PalmaresTones.below
                      : PalmaresTones.pass,
                ),
            ],
            highlightedIndexes: {if (sorted >= 0) sorted},
            highlightBorderColor: AppColors.bleuProfond,
            showValueLabels: true,
            showLeftAxis: false,
            minTop: _axisTop,
            valueLabelFormatter: (value) => value.round().toString(),
            onBarTap: (index) => onSort(branches[index].branche.ligneId),
          ),
          const SizedBox(height: AppSpacing.sm),
          ChartLegend(
            entries: [
              BarChartSegment(
                label: l10n.palmaresBranchesAverage,
                value: 0,
                color: PalmaresTones.pass,
              ),
              BarChartSegment(
                label: l10n.palmaresBranchesBelowLegend,
                value: 0,
                color: PalmaresTones.below,
              ),
            ],
          ),
          if (strength.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _Pill(
                  text: l10n.palmaresBranchesStrong(
                    strength.first.branche.libelleCourt,
                    PalmaresFormat.percent(strength.first.averagePercent!),
                  ),
                  ink: AppColors.bleuProfond,
                  surface: AppColors.bleuArdoiseSoft,
                ),
                _Pill(
                  text: l10n.palmaresBranchesWeak(
                    strength.last.branche.libelleCourt,
                    PalmaresFormat.percent(strength.last.averagePercent!),
                  ),
                  ink: PalmaresTones.belowInk,
                  surface: PalmaresTones.belowSurface,
                ),
                _Pill(
                  text: l10n.palmaresBranchesBelow(stats.weakBranches),
                  ink: AppColors.textSecondary,
                  surface: AppColors.papier,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// La répartition des élèves classés par tranche de 20 %.
class PalmaresDistributionCard extends StatelessWidget {
  final PalmaresStats stats;

  const PalmaresDistributionCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const width = PalmaresStats.binWidth;
    return EteeloStatsCard(
      title: l10n.palmaresDistributionTitle,
      subtitle: l10n.palmaresDistributionSubtitle,
      icon: Icons.stacked_bar_chart_rounded,
      tone: DashboardSense.marque,
      toneStrength: DashboardTones.forceDe(DashboardSense.marque),
      toneSurface: false,
      child: CycleBarChart(
        items: [
          for (final (i, count) in stats.bins.indexed)
            BarChartItem(
              label: l10n.palmaresDistributionBin(i * width, (i + 1) * width),
              value: count.toDouble(),
              color: (i + 1) * width <= PalmaresStats.passPercent
                  ? PalmaresTones.below
                  : PalmaresTones.pass,
            ),
        ],
        showValueLabels: true,
        showLeftAxis: false,
        minTop: 1,
        valueLabelFormatter: (value) => value.round().toString(),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color ink;
  final Color surface;

  const _Pill({required this.text, required this.ink, required this.surface});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: surface, borderRadius: AppRadius.brPill),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.tight,
      ),
      child: Text(text, style: AppTypography.labelMedium.copyWith(color: ink)),
    ),
  );
}
