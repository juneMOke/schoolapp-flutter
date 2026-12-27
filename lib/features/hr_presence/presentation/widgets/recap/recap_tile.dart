import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une tuile du bandeau : intitulé en capitales, chiffre, précision.
class RecapTile extends StatelessWidget {
  final String label;
  final String? hint;
  final Widget child;

  /// Le résultat : fond plus clair, bord or.
  final bool strong;
  final bool narrow;

  const RecapTile({
    super.key,
    required this.label,
    required this.child,
    this.hint,
    this.strong = false,
    this.narrow = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: narrow ? AppSpacing.md : AppSpacing.lg,
      vertical: AppSpacing.md,
    ),
    decoration: BoxDecoration(
      color: strong ? AppColors.kubaBannerTileHover : AppColors.kubaBannerTile,
      borderRadius: AppRadius.brLg,
      border: Border.all(
        color: strong ? AppColors.orDoux : AppColors.calendarBannerTileBorder,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.kubaBannerOnMuted,
            fontWeight: FontWeight.w600,
            letterSpacing: AppDimensions.enrollmentBannerOvertitleSpacing / 2,
          ),
        ),
        child,
        if (hint case final text?)
          Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
      ],
    ),
  );
}

/// Le « − » et le « = » entre deux tuiles.
class RecapSign extends StatelessWidget {
  final String sign;

  const RecapSign(this.sign, {super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: AppDimensions.hrPresRecapSign,
    child: Center(
      child: Text(
        sign,
        style: AppTypography.titleLarge.copyWith(
          color: AppColors.orDoux,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
