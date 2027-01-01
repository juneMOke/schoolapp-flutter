import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le bouton gris d'un en-tête de panneau, à côté des exports : « Tout
/// déplier », « Ouvrir la Réinscription ». 36 dp à l'œil, 48 au doigt.
class InsTdbSoftButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const InsTdbSoftButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.textPrimary,
      backgroundColor: AppColors.surfaceAlt,
      side: const BorderSide(color: AppColors.border),
      minimumSize: const Size(0, AppDimensions.exportButtonHeight),
      tapTargetSize: MaterialTapTargetSize.padded,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.exportButtonRadius),
      ),
      textStyle: AppTypography.labelMedium.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ),
    icon: Icon(icon, size: AppSpacing.lg),
    label: Text(label),
  );
}
