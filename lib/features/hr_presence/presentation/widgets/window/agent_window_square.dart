import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// Un bouton carré posé sur la tête sombre : 34 à l'œil, 48 au doigt.
class AgentWindowSquare extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const AgentWindowSquare({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: tooltip,
    icon: Icon(icon, size: AppDimensions.finCollectSwapIcon),
    color: AppColors.kubaBannerOn,
    disabledColor: AppColors.kubaBannerOnFaint,
    style: IconButton.styleFrom(
      fixedSize: const Size.square(AppDimensions.hrPresFileSquare),
      minimumSize: const Size.square(AppDimensions.hrPresFileSquare),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      backgroundColor: AppColors.kubaBannerTile,
      hoverColor: AppColors.kubaBannerTileHover,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
    ),
  );
}
