import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// La case d'un frais : carrée arrondie, elle se remplit de la couleur du
/// frais et rebondit (M8 : 0,6 → 1,2 → 1). Le geste est à la tête de carte.
class CollectCheck extends StatelessWidget {
  final bool checked;
  final Color color;

  const CollectCheck({super.key, required this.checked, required this.color});

  @override
  Widget build(BuildContext context) => EtBump(
    trigger: checked,
    from: AppDimensions.finCollectCheckFrom,
    peak: AppDimensions.finCollectCheckPeak,
    duration: AppMotion.layout,
    child: AnimatedContainer(
      duration: etDuration(context, AppMotion.fast),
      width: AppDimensions.finCollectCheck,
      height: AppDimensions.finCollectCheck,
      decoration: BoxDecoration(
        color: checked ? color : AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(
          AppDimensions.finCollectCheckRadius,
        ),
        border: Border.all(
          color: checked ? color : AppColors.finCollectCheckBorder,
          width: AppDimensions.finCollectCheckBorder,
        ),
      ),
      child: checked
          ? const Icon(
              Icons.check,
              size: AppDimensions.finCollectCheckIcon,
              color: AppColors.textOnDark,
            )
          : null,
    ),
  );
}
