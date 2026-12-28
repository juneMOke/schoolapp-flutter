import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';

/// L'étiquette d'une tuile (« compte séparé », « indicatif »).
class BannerTileTagPill extends StatelessWidget {
  final BannerTileTag tag;

  const BannerTileTagPill({super.key, required this.tag});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: tag.fill,
      borderRadius: AppRadius.brPill,
      border: tag.border == null ? null : Border.all(color: tag.border!),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      child: Text(
        tag.text,
        style: AppTypography.labelSmall.copyWith(color: tag.ink),
      ),
    ),
  );
}

/// La tendance d'une caisse (« ↗ +19 % ») sur le bandeau.
class BannerTrendPill extends StatelessWidget {
  final int percent;
  final String text;

  const BannerTrendPill({super.key, required this.percent, required this.text});

  @override
  Widget build(BuildContext context) {
    final up = percent >= 0;
    final ink = up
        ? AppColors.finDashTrendUpInk
        : AppColors.finDashTrendDownInk;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: up
            ? AppColors.finDashTrendUpFill
            : AppColors.finDashTrendDownFill,
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              up ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              size: AppDimensions.detailMiniIconSize,
              color: ink,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              text,
              style: AppTypography.labelSmall.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
