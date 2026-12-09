import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/core/components/charts/bar_chart_item.dart';
import 'package:school_app_flutter/core/components/charts/cycle_bar_chart.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_kpi_band.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_kpi_card_data.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les chiffres du cours à l'étape choisie, recalculés à chaque note : les
/// lignes complètes, la moyenne, la plus haute, celles sous la moitié, et la
/// répartition.
class CoteCourseStats extends StatelessWidget {
  final CoteCourseSummary summary;
  final int students;
  final bool showPartialNote;

  /// Un autre cours : les tuiles arrivent l'une après l'autre.
  final Object replayKey;

  const CoteCourseStats({
    super.key,
    required this.summary,
    required this.students,
    required this.showPartialNote,
    required this.replayKey,
  });

  static const _softPercent = 12;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final average = summary.averagePercent;
    final best = summary.bestCentis;
    final low = summary.lowestCentis;
    final max = summary.maxCentis ~/ 100;
    EteeloKpiCardData card(
      String label,
      String value,
      Color accent,
      IconData icon,
    ) => EteeloKpiCardData(
      label: label,
      valueText: value,
      accent: accent,
      accentSoft: DashboardTones.teinte(accent, _softPercent),
      icon: icon,
    );
    const width = CoteCourseSummary.binWidth;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultsCascade(
          index: 0,
          replayKey: replayKey,
          child: EteeloKpiBand(
            key: ValueKey(replayKey),
            cards: [
              card(
                l10n.coteCourseKpiComplete,
                l10n.coteCourseCount(summary.complete, students),
                DashboardSense.attendu,
                Icons.task_alt_rounded,
              ),
              card(
                l10n.coteCourseKpiAverage,
                average == null
                    ? '—'
                    : l10n.palmaresPercentValue(average.round().toString()),
                DashboardSense.marque,
                Icons.insights_outlined,
              ),
              card(
                l10n.coteCourseKpiBest,
                best == null ? '—' : formatCentis(best),
                DashboardSense.encaisse,
                Icons.emoji_events_outlined,
              ),
              card(
                l10n.coteCourseKpiLow,
                low == null ? '—' : formatCentis(low),
                AppColors.error,
                Icons.trending_down_rounded,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ResultsCascade(
          index: 4,
          replayKey: replayKey,
          child: Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: summary.below > 0
                  ? AppColors.coteBelowSoft
                  : AppColors.surfaceRaised,
              borderRadius: AppRadius.brLg,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.flag_outlined,
                  size: AppDimensions.detailMiniIconSize,
                  color: summary.below > 0
                      ? AppColors.warningInk
                      : AppColors.textMuted,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    summary.below > 0
                        ? l10n.coteLiveBelow(
                            summary.below,
                            formatCentis(summary.maxCentis ~/ 2),
                            max,
                          )
                        : l10n.coteLiveNoneBelow,
                    style: AppTypography.labelLarge.copyWith(
                      color: summary.below > 0
                          ? AppColors.warningInk
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ResultsCascade(
          index: 5,
          replayKey: replayKey,
          child: EteeloStatsCard(
            key: ValueKey(replayKey),
            title: l10n.coteCourseDistribution,
            subtitle: l10n.coteCourseDistributionSubtitle,
            icon: Icons.stacked_bar_chart_rounded,
            tone: DashboardSense.marque,
            toneStrength: DashboardTones.forceDe(DashboardSense.marque),
            toneSurface: false,
            child: CycleBarChart(
              items: [
                for (final (i, count) in summary.bins.indexed)
                  BarChartItem(
                    label: l10n.coteCourseBin(i * width, (i + 1) * width),
                    value: count.toDouble(),
                    color: (i + 1) * width <= 50
                        ? AppColors.terreCuite
                        : AppColors.bleuArdoise,
                  ),
              ],
              showValueLabels: true,
              showLeftAxis: false,
              minTop: 1,
              valueLabelFormatter: (value) => value.round().toString(),
            ),
          ),
        ),
        if (showPartialNote) ...[
          const SizedBox(height: AppSpacing.md),
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.bleuArdoiseSoft,
              borderRadius: AppRadius.brLg,
            ),
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Text(
                l10n.coteCoursePartialNote,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.bleuProfond,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
