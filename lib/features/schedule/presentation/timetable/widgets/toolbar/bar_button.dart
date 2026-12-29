import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

enum BarButtonTone { filled, outlined, quiet }

/// Un geste de la barre d'outils, en pilule : plein (Modifier, Publier),
/// contour (Copier…) ou discret (Imprimer, Abandonner). [muted] : éteint, il
/// garde un fond beige (Annuler). [iconOnly] : rond, le libellé en info-bulle.
class BarButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final BarButtonTone tone;
  final bool muted;
  final bool iconOnly;

  /// Pourquoi le bouton est éteint, ou ce qu'il fait.
  final String? tooltip;
  final VoidCallback? onPressed;

  const BarButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tone = BarButtonTone.quiet,
    this.muted = false,
    this.iconOnly = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final filled = tone == BarButtonTone.filled;
    final outlined = tone == BarButtonTone.outlined || iconOnly;
    final off = onPressed == null;
    final style = TextButton.styleFrom(
      backgroundColor: filled
          ? AppColors.terreCuite
          : outlined
          ? AppColors.surfaceRaised
          : null,
      foregroundColor: filled ? AppColors.textOnDark : AppColors.bleuArdoise,
      disabledBackgroundColor: filled || muted ? AppColors.stateDisabled : null,
      disabledForegroundColor: AppColors.textMuted,
      side: outlined
          ? BorderSide(color: off ? AppColors.border : AppColors.bleuArdoise)
          : null,
      shape: iconOnly ? const CircleBorder() : const StadiumBorder(),
      minimumSize: iconOnly
          ? const Size.square(AppDimensions.minTouchTarget)
          : const Size(0, AppDimensions.agdTtBarButton),
      fixedSize: iconOnly
          ? const Size.square(AppDimensions.minTouchTarget)
          : null,
      padding: iconOnly
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      visualDensity: VisualDensity.standard,
      tapTargetSize: MaterialTapTargetSize.padded,
      textStyle: AppTypography.labelLarge,
    );
    final picture = Icon(icon, size: AppDimensions.agdTtStepIcon);
    final button = TextButton(
      onPressed: onPressed,
      style: style,
      child: iconOnly
          ? Semantics(label: tooltip ?? label, child: picture)
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                picture,
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ],
            ),
    );
    final message = tooltip ?? (iconOnly ? label : null);
    return message == null
        ? button
        : Tooltip(
            message: message,
            excludeFromSemantics: iconOnly,
            child: button,
          );
  }
}
