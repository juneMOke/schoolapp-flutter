import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Pastille blanche cernée de gris du tableau de bord Finances : « Effacer les
/// filtres », « Ouvrir le journal ».
class FinDashPillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool iconTrailing;
  final VoidCallback? onPressed;

  const FinDashPillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.iconTrailing = false,
  });

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.bleuProfond,
      backgroundColor: AppColors.surfaceRaised,
      side: const BorderSide(color: AppColors.border),
      shape: const StadiumBorder(),
      minimumSize: const Size(0, AppDimensions.minTouchTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      textStyle: AppTypography.labelMedium.copyWith(
        fontWeight: FontWeight.w600,
      ),
    ),
    onPressed: onPressed,
    iconAlignment: iconTrailing ? IconAlignment.end : IconAlignment.start,
    icon: Icon(icon, size: AppDimensions.detailMiniIconSize),
    label: Text(label),
  );
}
