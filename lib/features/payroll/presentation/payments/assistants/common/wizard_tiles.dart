import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un chiffre de l'assistant. [key] : il reste montré au téléphone.
typedef WizardTile = ({
  IconData icon,
  String label,
  String value,
  String? detail,
  bool highlight,
  bool key,
});

/// Les chiffres qui suivent les choix ; au téléphone, les deux qui comptent.
class WizardTiles extends StatelessWidget {
  final List<WizardTile> tiles;
  final bool narrow;

  const WizardTiles({super.key, required this.tiles, required this.narrow});

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        for (final tile in tiles)
          if (!narrow || tile.key) Expanded(child: _tile(tile)),
      ],
    ),
  );

  Widget _tile(WizardTile tile) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      color: tile.highlight
          ? AppColors.orDoux.withValues(alpha: 0.2)
          : AppColors.kubaBannerTile,
      borderRadius: AppRadius.brMd,
      border: Border.all(
        color: tile.highlight
            ? AppColors.orDoux.withValues(alpha: 0.6)
            : AppColors.kubaBannerTileHover,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: AppSpacing.xs,
          children: [
            Icon(
              tile.icon,
              size: AppSpacing.md,
              color: AppColors.kubaBannerOnMuted,
            ),
            Expanded(
              child: Text(
                tile.label,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.kubaBannerOnMuted,
                ),
              ),
            ),
          ],
        ),
        Text(
          tile.value,
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.kubaBannerOn,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (tile.detail case final detail? when !narrow)
          Text(
            detail,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
      ],
    ),
  );
}
