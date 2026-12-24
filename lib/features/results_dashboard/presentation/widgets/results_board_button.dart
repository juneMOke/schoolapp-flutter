import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Les boutons ronds du tableau de bord v2 : contour ardoise, ou terre cuite
/// plein ([primary]).
class ResultsBoardButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  /// La hauteur à la souris ; au doigt, 48 au moins.
  final double height;

  const ResultsBoardButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.height = AppDimensions.minTouchTarget,
  });

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      minimumSize: Size(0, pointerTarget(context, height)),
      padding: EdgeInsets.symmetric(
        horizontal: primary ? AppDimensions.rdPanelPad : AppSpacing.lg,
      ),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      // La densité du poste retirerait 8 px à la hauteur voulue.
      visualDensity: VisualDensity.standard,
      shape: const StadiumBorder(),
      textStyle: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w600),
      foregroundColor: primary
          ? AppColors.surfaceRaised
          : AppColors.bleuArdoise,
      backgroundColor: primary ? AppColors.terreCuite : AppColors.surfaceRaised,
      disabledBackgroundColor: primary ? AppColors.rdMedallionBorder : null,
      side: primary
          ? BorderSide.none
          : const BorderSide(color: AppColors.bleuArdoise),
    );
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: AppDimensions.rdTabIcon),
      label: Text(
        label,
        maxLines: 2,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
      ),
      style: style,
    );
  }
}
