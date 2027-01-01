import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un geste secondaire sur le bandeau : pilule au contour clair.
class CoursHeroOutlineButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  const CoursHeroOutlineButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: Icon(icon, size: AppDimensions.agendaActionIcon),
    label: Text(label),
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.kubaBannerOn,
      disabledForegroundColor: AppColors.kubaBannerOnMuted,
      side: const BorderSide(color: AppColors.resultsBannerLine),
      shape: const StadiumBorder(),
      textStyle: AppTypography.labelLarge,
      minimumSize: const Size(0, AppDimensions.minTouchTarget),
    ),
  );
}
