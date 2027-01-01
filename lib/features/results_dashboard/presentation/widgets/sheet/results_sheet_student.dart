import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_medal.dart';

/// L'élève en tête de sa fiche : photo cerclée de son rang, nom, pastilles
/// et l'anneau de sa moyenne.
class ResultsSheetStudent extends StatelessWidget {
  final Widget Function(double size) avatar;
  final String name;

  /// `null` : non classé, sans médaille.
  final int? place;
  final double? percent;
  final int seuil;
  final List<Widget> pills;

  /// Au lieu de l'anneau : le chiffre et les points du palmarès.
  final Widget? trailing;

  const ResultsSheetStudent({
    super.key,
    required this.avatar,
    required this.name,
    required this.place,
    required this.percent,
    required this.seuil,
    required this.pills,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final ring = ResultsMedal.colorsOf(place ?? 0);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(AppDimensions.rdPodiumRing),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors:
                  ring ??
                  const [
                    AppColors.resultsBannerLine,
                    AppColors.resultsBannerLine,
                  ],
            ),
          ),
          child: avatar(
            AppDimensions.rcvSheetAvatar - 2 * AppDimensions.rdPodiumRing,
          ),
        ),
        const SizedBox(width: AppDimensions.rdTilePad),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  name,
                  style: AppTypography.rdSerif.copyWith(
                    color: AppColors.kubaBannerOn,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: pills,
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.md),
          trailing!,
        ] else if (percent case final percent?) ...[
          const SizedBox(width: AppSpacing.md),
          SizedBox.square(
            dimension: AppDimensions.rcvSheetRing,
            child: CustomPaint(
              painter: ResultsRingPainter(
                fraction: percent / 100,
                color: resultsRateTone(percent, seuil),
                stroke: AppDimensions.rdRingDialogStroke,
                track: AppColors.rdTileTrack,
              ),
              child: Center(
                child: MediaQuery.withNoTextScaling(
                  child: Text(
                    '${ResultsFormat.rate(percent, seuil)}%',
                    style: AppTypography.rdFriseValue.copyWith(
                      fontSize: AppTypography.titleMedium.fontSize! + 1,
                      color: AppColors.kubaBannerOn,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Une pastille de l'en-tête : le rang, la mention.
class ResultsSheetPill extends StatelessWidget {
  final String text;
  final Color ink;
  final Color fill;

  const ResultsSheetPill({
    super.key,
    required this.text,
    this.ink = AppColors.kubaBannerOn,
    this.fill = AppColors.rdTileTrack,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brPill),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.rdFriseGap,
        vertical: AppSpacing.xs / 2 + 1,
      ),
      child: Text(
        text,
        style: AppTypography.labelMedium.copyWith(
          color: ink,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
    ),
  );
}
