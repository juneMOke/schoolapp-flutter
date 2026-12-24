import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';

/// Les chiffres d'un bandeau : une rangée, ou deux par deux au téléphone.
class ResultsHeroTiles extends StatelessWidget {
  final List<Widget> tiles;

  const ResultsHeroTiles({super.key, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final twoByTwo = ResultsHeroFrame.isNarrow(context);
    Widget row(int from, int to) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = from; i < to; i++) ...[
            if (i > from)
              SizedBox(width: twoByTwo ? AppSpacing.sm : AppSpacing.md),
            Expanded(
              child: i < tiles.length
                  ? EtRiseIn(
                      delay: AppMotion.panelStep * (i + 4),
                      child: tiles[i],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
    if (!twoByTwo) return row(0, tiles.length);
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          row(i, i + 2),
        ],
      ],
    );
  }
}

/// Un chiffre du bandeau : libellé, valeur, écart, jauge et précision.
class ResultsHeroTile extends StatelessWidget {
  final String label;
  final double? value;
  final String unit;
  final double? delta;
  final double? percent;
  final Color color;
  final String detail;

  const ResultsHeroTile({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.percent,
    required this.color,
    required this.detail,
    this.delta,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOnMuted,
      fontWeight: FontWeight.w400,
    );
    final points = delta == null ? null : ResultsFormat.deltaPoints(delta!);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResultsHeroFrame.isNarrow(context)
            ? AppSpacing.md
            : AppDimensions.rdTilePad,
        vertical: ResultsHeroFrame.isNarrow(context)
            ? AppDimensions.rdFriseGap
            : AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.kubaBannerTile,
        borderRadius: BorderRadius.circular(AppDimensions.rdTileRadius),
        border: Border.all(color: AppColors.calendarBannerTileBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
          const SizedBox(height: AppSpacing.xs / 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.bottomStart,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      ResultsCount(
                        value: value,
                        format: ResultsFormat.whole,
                        style: AppTypography.rdTileFigure.copyWith(
                          fontSize: ResultsHeroFrame.isNarrow(context)
                              ? AppTypography.rdSerif.fontSize
                              : null,
                          color: AppColors.kubaBannerOn,
                        ),
                      ),
                      if (unit.isNotEmpty && value != null) ...[
                        const SizedBox(width: AppSpacing.tight),
                        Text(
                          unit,
                          style: AppTypography.resultsBannerText.copyWith(
                            color: AppColors.kubaBannerOnMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (points != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Text(
                  l10n.rtbDeltaPts(points > 0 ? '+$points' : '$points'),
                  style: AppTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: points < 0
                        ? AppColors.resultsBannerDanger
                        : AppColors.rdTileUp,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.tight - 1),
          ResultsGauge(
            percent: percent,
            color: color,
            track: AppColors.rdTileTrack,
            height: AppDimensions.rdTileGauge,
          ),
          const SizedBox(height: AppSpacing.tight - 1),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted.copyWith(fontSize: AppTypography.labelSmall.fontSize),
          ),
        ],
      ),
    );
  }
}
