import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';

/// Un bouton à contour du palmarès (Imprimer, Excel) : il se soulève au
/// survol (spec §4.10). `onPressed` nul : grisé (une impression en cours).
class PalmaresOutlinedAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const PalmaresOutlinedAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => ResultsLift(
    radius: AppDimensions.tonePillRadius,
    child: OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.bleuProfond,
        minimumSize: const Size(0, AppDimensions.minTouchTarget),
        side: const BorderSide(color: AppColors.rtbOutlineButton),
        textStyle: AppTextStyles.action,
      ),
    ),
  );
}

/// Le bouton or (Mode cérémonie, Cérémonie) : il se soulève et un reflet le
/// traverse au survol (spec §4.10).
class PalmaresGoldAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const PalmaresGoldAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => ResultsLift(
    radius: AppDimensions.tonePillRadius,
    child: ResultsShine(
      onHover: true,
      radius: AppDimensions.tonePillRadius,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.orDoux,
          foregroundColor: AppColors.bleuProfond,
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
          textStyle: AppTextStyles.action,
        ),
      ),
    ),
  );
}
