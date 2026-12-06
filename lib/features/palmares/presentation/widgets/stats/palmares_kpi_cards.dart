import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_stats.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le cadre commun des chiffres du palmarès.
class PalmaresKpiFrame extends StatelessWidget {
  final Widget child;

  const PalmaresKpiFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brCard,
      border: Border.all(color: AppColors.border),
    ),
    child: child,
  );
}

/// Un anneau rempli à [value] (de 0 à 1), le chiffre au centre, et ce qu'il
/// veut dire à côté.
class PalmaresRingCard extends StatelessWidget {
  final double value;
  final Color color;
  final String center;
  final String label;
  final List<(String, Color)> lines;

  const PalmaresRingCard({
    super.key,
    required this.value,
    required this.color,
    required this.center,
    required this.label,
    required this.lines,
  });

  @override
  Widget build(BuildContext context) => PalmaresKpiFrame(
    child: Row(
      children: [
        SizedBox.square(
          dimension: AppDimensions.palmaresRing,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: value.clamp(0, 1),
                strokeWidth: AppDimensions.palmaresRingStroke,
                color: color,
                backgroundColor: AppColors.papier,
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(
                    AppDimensions.palmaresRingStroke,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      center,
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.bleuProfond,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              for (final (text, ink) in lines) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  text,
                  style: AppTypography.bodySmall.copyWith(
                    color: ink,
                    fontWeight: ink == AppColors.textSecondary
                        ? null
                        : FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

/// L'effectif : le nombre, puis deux barres — filles et garçons, classés et
/// non classés.
class PalmaresEffectifCard extends StatelessWidget {
  final PalmaresStats stats;

  const PalmaresEffectifCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final caption = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    Widget legend(String left, String right) => Row(
      children: [
        Expanded(child: Text(left, style: caption)),
        Text(right, style: caption),
      ],
    );
    return PalmaresKpiFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  l10n.palmaresKpiEffectif,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Text(
                '${stats.effectif}',
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.bleuProfond,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _SplitBar([
            (stats.girls, AppColors.enrollmentStatsFemale),
            (stats.boys, AppColors.enrollmentStatsMale),
          ]),
          const SizedBox(height: AppSpacing.xs),
          legend(
            l10n.palmaresKpiGirls(stats.girls),
            l10n.palmaresKpiBoys(stats.boys),
          ),
          const SizedBox(height: AppSpacing.sm),
          _SplitBar([
            (stats.ranked.length, AppColors.bleuProfond),
            (stats.notRanked, AppColors.borderStrong),
          ]),
          const SizedBox(height: AppSpacing.xs),
          legend(
            l10n.palmaresKpiRanked(stats.ranked.length),
            l10n.palmaresKpiNotRanked(stats.notRanked),
          ),
        ],
      ),
    );
  }
}

class _SplitBar extends StatelessWidget {
  final List<(int, Color)> parts;

  const _SplitBar(this.parts);

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final p in parts)
        if (p.$1 > 0) p,
    ];
    return ClipRRect(
      borderRadius: AppRadius.brSm,
      child: SizedBox(
        height: AppDimensions.palmaresKpiBar,
        child: shown.isEmpty
            ? const ColoredBox(color: AppColors.papier)
            : Row(
                children: [
                  for (final (count, color) in shown)
                    Expanded(
                      flex: count,
                      child: ColoredBox(color: color),
                    ),
                ],
              ),
      ),
    );
  }
}

/// L'écart des pourcentages, pour la carte de la moyenne.
String palmaresSpread(AppLocalizations l10n, PalmaresStats stats) =>
    stats.lowest == null
    ? PalmaresFormat.dash
    : l10n.palmaresKpiAverageSpread(
        PalmaresFormat.percent(stats.lowest!),
        PalmaresFormat.percent(stats.highest!),
      );
