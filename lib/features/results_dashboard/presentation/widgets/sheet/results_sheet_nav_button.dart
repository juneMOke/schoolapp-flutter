import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// Un bouton carré de l'en-tête de la fiche : ‹ › ×.
class ResultsSheetNavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const ResultsSheetNavButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final side = pointerTarget(context, AppDimensions.rdMedallion);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: AppDimensions.rdMedallionIcon),
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        fixedSize: Size.square(side),
        minimumSize: Size.square(side),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: AppColors.kubaBannerOn,
        disabledForegroundColor: AppColors.kubaBannerOnFaint,
        backgroundColor: AppColors.rdTileTrack,
        disabledBackgroundColor: AppColors.kubaBannerTile,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
      ),
    );
  }
}
