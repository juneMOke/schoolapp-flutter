import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Un bouton à libellé posé sur un [KubaBanner] : contour clair (secondaire)
/// ou terre cuite plein (primaire). Né dans Première inscription v2 (« Séance
/// photo », « Nouvelle inscription »).
class KubaBannerAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool primary;

  /// Prend toute la largeur reçue (boutons sous le titre, sous 820).
  final bool expand;

  const KubaBannerAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(expand ? double.infinity : 0, AppDimensions.minTouchTarget),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.all(AppRadius.pill)),
      ),
      textStyle: const WidgetStatePropertyAll(AppTypography.labelLarge),
      foregroundColor: const WidgetStatePropertyAll(AppColors.kubaBannerOn),
      backgroundColor: WidgetStatePropertyAll(
        primary
            ? AppColors.terreCuite
            : AppColors.kubaBannerOn.withValues(
                alpha: AppDimensions.kubaBannerActionVeil,
              ),
      ),
      side: WidgetStatePropertyAll(
        primary
            ? BorderSide.none
            : const BorderSide(color: AppColors.presenceMarkOnBannerFaint),
      ),
      overlayColor: WidgetStatePropertyAll(
        AppColors.kubaBannerOn.withValues(
          alpha: AppDimensions.kubaBannerActionVeil,
        ),
      ),
    );
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon, size: AppDimensions.kubaBannerActionIcon),
      label: Text(label, overflow: TextOverflow.ellipsis),
    );
  }
}
