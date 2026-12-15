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

  /// Un plein d'une autre couleur que la terre cuite, et son encre (« Désactiver »
  /// en or sur la barre de sélection). Sans eux, le bouton garde son style.
  final Color? fill;
  final Color? ink;

  /// Ce qu'un bouton grisé explique au survol (plafond, hors ligne).
  final String? tooltip;

  const KubaBannerAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
    this.expand = false,
    this.fill,
    this.ink,
    this.tooltip,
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
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? AppColors.kubaBannerOn.withValues(
                alpha: AppDimensions.kubaBannerActionDisabled,
              )
            : ink ?? AppColors.kubaBannerOn,
      ),
      backgroundColor: WidgetStatePropertyAll(
        fill ??
            (primary
                ? AppColors.terreCuite
                : AppColors.kubaBannerOn.withValues(
                    alpha: AppDimensions.kubaBannerActionVeil,
                  )),
      ),
      side: WidgetStatePropertyAll(
        primary || fill != null
            ? BorderSide.none
            : const BorderSide(color: AppColors.presenceMarkOnBannerFaint),
      ),
      overlayColor: WidgetStatePropertyAll(
        AppColors.kubaBannerOn.withValues(
          alpha: AppDimensions.kubaBannerActionVeil,
        ),
      ),
    );
    final button = OutlinedButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon, size: AppDimensions.kubaBannerActionIcon),
      label: Text(label, overflow: TextOverflow.ellipsis),
    );
    final tip = tooltip;
    return tip == null ? button : Tooltip(message: tip, child: button);
  }
}
