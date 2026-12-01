import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Bouton-icône compact du pied mobile (icône seule + tooltip). `primary` =
/// plein terre cuite (action suivante), sinon bordé bleu ardoise (Précédent /
/// Enregistrer). Gère états désactivé et chargement.
class EnrollmentStepperNavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool primary;
  final bool isLoading;

  const EnrollmentStepperNavButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.primary = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;

    final Color background;
    final Color foreground;
    final ShapeBorder shape;
    if (primary) {
      background = enabled ? AppColors.terreCuite : AppColors.stateDisabled;
      foreground = enabled ? AppColors.blancCasse : AppColors.textMuted;
      shape = const CircleBorder();
    } else {
      background = AppColors.surface;
      foreground = enabled ? AppColors.bleuArdoise : AppColors.textMuted;
      shape = CircleBorder(
        side: BorderSide(
          color: enabled ? AppColors.bleuArdoise : AppColors.stateDisabled,
          width: 1.5,
        ),
      );
    }

    final content = isLoading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(foreground),
            ),
          )
        : Icon(icon, size: 20, color: foreground);

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: tooltip,
        child: Material(
          color: background,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: AppDimensions.minTouchTarget,
              height: AppDimensions.minTouchTarget,
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );
  }
}
