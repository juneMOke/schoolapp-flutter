import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Une moyenne en barre, avec un trait repère : le seuil au classement, la
/// moyenne du niveau ou de la classe ailleurs.
class ClassThresholdBar extends StatelessWidget {
  final double? value;
  final double? marker;
  final Color color;
  final double height;

  /// Un repère franc qui dépasse de la barre ; sinon un trait discret.
  final bool bold;
  final bool fade;

  /// Un repère fin qui dépasse un peu (la fiche).
  final bool thin;

  const ClassThresholdBar({
    super.key,
    required this.value,
    required this.marker,
    required this.color,
    this.height = AppDimensions.rcvBarHeight,
    this.bold = false,
    this.fade = false,
    this.thin = false,
  });

  double get _tick => bold
      ? AppDimensions.rcvTickBold
      : thin
      ? AppDimensions.rcvTickThin
      : height;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    alignment: Alignment.center,
    children: [
      ResultsGauge(
        percent: value,
        color: color,
        fade: fade,
        roundEnd: true,
        track: AppColors.rdNeutralSoft,
        height: height,
      ),
      if (marker != null)
        Positioned.fill(
          top: (height - _tick) / 2,
          bottom: (height - _tick) / 2,
          child: Align(
            alignment: AlignmentDirectional(
              2 * marker!.clamp(0, 100) / 100 - 1,
              0,
            ),
            child: SizedBox(
              width: bold ? AppDimensions.rdRowEdge : (thin ? 1.5 : 2),
              height: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: bold || thin
                      ? AppColors.bleuProfond
                      : AppColors.rcvThresholdTick,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
