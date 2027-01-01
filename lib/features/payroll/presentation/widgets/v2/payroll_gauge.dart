import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// Une jauge fine qui se remplit à l'arrivée ; posée d'emblée en mouvement
/// réduit. Le chiffre qu'elle illustre est toujours écrit à côté.
class PayrollGauge extends StatelessWidget {
  /// De 0 à 1.
  final double value;
  final Color color;
  final Color track;

  const PayrollGauge({
    super.key,
    required this.value,
    this.color = AppColors.vertSavane,
    this.track = AppColors.surfaceAlt,
  });

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.brPill,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.cascade,
      curve: AppMotion.outCurve,
      builder: (context, part, _) => LinearProgressIndicator(
        value: part,
        minHeight: AppDimensions.payrollGaugeHeight,
        color: color,
        backgroundColor: track,
      ),
    ),
  );
}
