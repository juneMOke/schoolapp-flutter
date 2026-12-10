import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_mini_bars.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cinq tranches de la répartition, à la couleur de la grille : sous la
/// moitié en corail, autour de la moitié en bleu, au-dessus en vert.
List<ResultsBar> coteDistributionBars(CoteCourseSummary summary) => [
  for (final (i, count) in summary.bins.indexed)
    (
      count: count,
      color: (i + 1) * CoteCourseSummary.binWidth <= 40
          ? AppColors.rtbFail
          : i * CoteCourseSummary.binWidth < 60
          ? AppColors.rtbMid
          : AppColors.rtbGood,
    ),
];

/// Le ruban des statistiques en direct (S14, S15) : l'anneau des saisies,
/// la moyenne, la plus haute, la plus basse, « sous la moitié » et la
/// mini-répartition. Les chiffres défilent à chaque note ; un autre cours
/// ([replayKey]) retrace l'anneau et refait pousser les barres. Complet,
/// l'anneau passe au vert avec un halo.
class CoteCourseRibbon extends StatelessWidget {
  final CoteCourseSummary summary;
  final int students;
  final Object replayKey;

  const CoteCourseRibbon({
    super.key,
    required this.summary,
    required this.students,
    required this.replayKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final max = summary.maxCentis ~/ 100;
    final average = summary.averagePercent;
    final high = summary.bestCentis;
    final low = summary.lowestCentis;
    final below = summary.below;
    final done = summary.complete;
    String centis(int? c) => c == null ? '—' : formatCentis(c);
    final valueStyle = AppTypography.titleLarge.copyWith(
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget score(int? value, Color ink) => Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: centis(value),
            style: valueStyle.copyWith(color: ink),
          ),
          if (value != null)
            TextSpan(
              text: ' /$max',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
        ],
      ),
    );

    final entered = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ResultsRing(
          fraction: students == 0 ? 0 : done / students,
          replayKey: replayKey,
        ),
        const SizedBox(width: AppSpacing.sm),
        _Figure(
          label: l10n.coteRibbonEntered,
          value: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$done',
                  style: valueStyle.copyWith(color: AppColors.bleuProfond),
                ),
                TextSpan(
                  text: ' ${l10n.coteRibbonOf(students)}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    final averageFigure = _Figure(
      label: l10n.coteRibbonAverage,
      value: ResultsCount(
        value: average,
        format: (v) => l10n.palmaresPercentValue(v.round().toString()),
        style: valueStyle.copyWith(color: AppColors.bleuArdoise),
      ),
    );
    final highFigure = _Figure(
      label: l10n.coteRibbonHigh,
      value: score(high, AppColors.vertSavane),
    );
    final lowFigure = _Figure(
      label: l10n.coteRibbonLow,
      value: score(low, AppColors.error),
    );
    final belowFigure = AnimatedContainer(
      duration: resultsMotion(context) ? AppMotion.layout : Duration.zero,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: below > 0 ? AppColors.coteBelowSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimensions.coteListItemRadius),
      ),
      child: _Figure(
        label: l10n.coteRibbonBelow,
        value: Text(
          '$below',
          style: valueStyle.copyWith(
            color: below > 0 ? AppColors.warningInk : AppColors.textMuted,
          ),
        ),
      ),
    );
    final bars = ResultsMiniBars(
      bars: coteDistributionBars(summary),
      replayKey: replayKey,
    );

    return Semantics(
      container: true,
      label: l10n.coteRibbonSemantics(
        done,
        students,
        average == null
            ? '—'
            : l10n.palmaresPercentValue(average.round().toString()),
        centis(high),
        centis(low),
        below,
      ),
      child: ExcludeSemantics(
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.coteRibbonSurface,
            borderRadius: BorderRadius.circular(AppDimensions.coteRibbonRadius),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: AppColors.coteRibbonShadow,
                blurRadius: AppDimensions.coteRibbonBlur,
                offset: Offset(0, AppDimensions.coteRibbonShadowY),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Sur deux lignes (téléphone), les filets ouvriraient la
              // seconde : ils ne restent que sur une ligne.
              final rules =
                  constraints.maxWidth >= AppDimensions.coteRibbonOneLineMin;
              final figures = [
                entered,
                averageFigure,
                highFigure,
                lowFigure,
                belowFigure,
              ];
              final wrap = Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final (i, f) in figures.indexed)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (rules && i > 0 && i < figures.length - 1) ...[
                          const _Rule(),
                          const SizedBox(width: AppSpacing.md),
                        ],
                        f,
                      ],
                    ),
                  // Étroit : la répartition suit les chiffres, sans place
                  // réservée à droite.
                  if (!rules) bars,
                ],
              );
              if (!rules) return wrap;
              return Row(
                children: [
                  Expanded(child: wrap),
                  const _Rule(),
                  const SizedBox(width: AppSpacing.sm),
                  bars,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  final String label;
  final Widget value;

  const _Figure({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      value,
    ],
  );
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: AppDimensions.coteRibbonDivider,
    child: VerticalDivider(width: 1, color: AppColors.border),
  );
}
