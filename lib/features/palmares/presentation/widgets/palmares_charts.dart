import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_stats.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/stats/palmares_branch_chart.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strength = stats.byStrength;
    final legendStyle = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    Widget legend(Widget mark, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: AppSpacing.tight),
        Flexible(child: Text(text, style: legendStyle)),
      ],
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
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              legend(
                Container(
                  width: AppDimensions.palmaresLegendSwatch,
                  height: AppDimensions.palmaresLegendSwatch,
                  color: PalmaresTones.pass,
                ),
                l10n.palmaresBranchesAverage,
              ),
              legend(const PalmaresBestDot(), l10n.palmaresBranchesBestLegend),
              legend(
                const PalmaresHalfLine(
                  width: AppDimensions.palmaresLegendSwatch + AppSpacing.xs,
                ),
                l10n.palmaresBranchesHalfLegend,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          PalmaresBranchChart(
            branches: stats.branches,
            codes: codes,
            sortedLigneId: sortedLigneId,
            onSort: onSort,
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
