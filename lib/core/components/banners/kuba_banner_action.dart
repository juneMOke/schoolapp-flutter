import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un bouton à libellé posé sur un [KubaBanner] : contour clair (secondaire)
/// ou terre cuite plein (primaire). Né dans Première inscription v2 (« Séance
/// photo », « Nouvelle inscription »).
class KubaBannerAction extends StatelessWidget {
  final String label;

  /// `null` : le libellé seul (« Annuler » de la barre de sélection).
  final IconData? icon;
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

  /// Hauteur dessinée ; la cible tactile reste de 48. `null` : 48 dessinés.
  final double? height;

  /// Le style du libellé ; `null` : celui de tous les bandeaux.
  final TextStyle? labelStyle;

  /// L'ombre portée du bouton (Dépenses) ; aucune par défaut.
  final List<BoxShadow>? glow;

  /// La couleur de l'icône ; `null` : celle du libellé.
  final Color? iconColor;

  /// Les coins ; `null` : une pilule.
  final BorderRadius? corners;

  const KubaBannerAction({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.primary = false,
    this.expand = false,
    this.fill,
    this.ink,
    this.tooltip,
    this.height,
    this.labelStyle,
    this.glow,
    this.iconColor,
    this.corners,
  });

  @override
  Widget build(BuildContext context) {
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(
          expand ? double.infinity : 0,
          height ?? AppDimensions.minTouchTarget,
        ),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: corners ?? AppRadius.brPill),
      ),
      tapTargetSize: height == null ? null : MaterialTapTargetSize.padded,
      visualDensity: height == null ? null : VisualDensity.standard,
      textStyle: WidgetStatePropertyAll(
        labelStyle ??
            (height == null
                ? AppTypography.labelLarge
                : AppTypography.finance.copyWith(fontWeight: FontWeight.w600)),
      ),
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
    final icon = this.icon;
    final label = Text(this.label, overflow: TextOverflow.ellipsis);
    final button = icon == null
        ? OutlinedButton(onPressed: onPressed, style: style, child: label)
        : OutlinedButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(
              icon,
              size: AppDimensions.kubaBannerActionIcon,
              color: iconColor,
            ),
            label: label,
          );
    final tip = tooltip;
    final glow = this.glow;
    // L'ombre suit la forme dessinée, pas la cible tactile autour.
    final lit = glow == null
        ? button
        : Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: Center(
                  child: Container(
                    height: height ?? AppDimensions.minTouchTarget,
                    decoration: BoxDecoration(
                      borderRadius: corners ?? AppRadius.brPill,
                      boxShadow: glow,
                    ),
                  ),
                ),
              ),
              button,
            ],
          );
    return tip == null ? lit : Tooltip(message: tip, child: lit);
  }
}
