import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_school.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_medal.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe : son rang, sa jauge avec le trait du seuil, l'écart, le taux.
class ResultsClassRow extends StatelessWidget {
  final int place;
  final ResultsRankedClass classe;
  final int seuil;
  final VoidCallback onTap;

  const ResultsClassRow({
    super.key,
    required this.place,
    required this.classe,
    required this.seuil,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = resultsRateTone(classe.tauxReussite, seuil);
    final muted = AppTypography.rdMicro.copyWith(color: AppColors.textMutedAa);
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          classe.classe,
          // « 5ème Année Primaire » et « … B » ne diffèrent que par la fin.
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.rdClassName.copyWith(
            color: AppColors.bleuProfond,
          ),
        ),
        if (classe.niveau != classe.classe)
          Text(
            classe.niveau,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
      ],
    );
    final gauge = Stack(
      children: [
        ResultsGauge(
          percent: classe.tauxReussite,
          color: tone,
          fade: true,
          track: AppColors.rdNeutralSoft,
          height: AppDimensions.rdRankBarHeight,
        ),
        Positioned.fill(
          child: Align(
            alignment: Alignment(2 * seuil / 100 - 1, 0),
            child: const VerticalDivider(
              width: 1,
              thickness: 1,
              color: AppColors.bleuProfond,
            ),
          ),
        ),
      ],
    );
    final rate = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          classe.tauxReussite == null
              ? '—'
              : '${ResultsFormat.whole(classe.tauxReussite)}%',
          maxLines: 1,
          style: AppTypography.titleMedium.copyWith(
            fontFamily: AppTypography.rdTab.fontFamily,
            fontSize: AppTypography.titleLarge.fontSize,
            fontWeight: FontWeight.w700,
            height: 1.2,
            color: tone,
          ),
        ),
        Text(
          l10n.rdAverageShort(ResultsFormat.whole(classe.moyenne)),
          maxLines: 1,
          style: muted,
        ),
      ],
    );
    const chevron = Icon(
      Icons.chevron_right_rounded,
      size: AppDimensions.rdTabIcon,
      color: AppColors.textMutedAa,
    );
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.rdFriseCellRadius),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide =
                constraints.maxWidth >= AppBreakpoints.resultsRankRowMin;
            return ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppDimensions.rdRankRow - 1,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? AppSpacing.sm : AppSpacing.tight,
                  vertical: AppSpacing.tight,
                ),
                child: Row(
                  children: [
                    ResultsMedal(place: place),
                    SizedBox(
                      width: wide ? AppDimensions.rdTabPad : AppSpacing.md,
                    ),
                    if (wide) ...[
                      Expanded(child: name),
                      SizedBox(width: AppDimensions.rdRankBar, child: gauge),
                      SizedBox(
                        width: AppDimensions.rdRankDelta,
                        child: _delta(),
                      ),
                      SizedBox(width: AppDimensions.rdRankRate, child: rate),
                      const SizedBox(width: AppDimensions.rdTilePad),
                      chevron,
                    ] else
                      Expanded(
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: name),
                                const SizedBox(width: AppSpacing.sm),
                                rate,
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                Expanded(child: gauge),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minWidth: AppDimensions.rdRankDelta,
                                  ),
                                  child: _delta(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _delta() {
    final delta = classe.tauxDeltaPts;
    if (delta == null) return const SizedBox.shrink();
    final points = ResultsFormat.deltaPoints(delta);
    return Text(
      switch (points) {
        0 => '=',
        > 0 => '▲ +$points',
        _ => '▼ $points',
      },
      textAlign: TextAlign.end,
      maxLines: 1,
      style: AppTypography.labelMedium.copyWith(
        fontWeight: FontWeight.w600,
        color: switch (points) {
          0 => AppColors.textMutedAa,
          > 0 => AppColors.rdReadyInk,
          _ => AppColors.rdLateInk,
        },
      ),
    );
  }
}
