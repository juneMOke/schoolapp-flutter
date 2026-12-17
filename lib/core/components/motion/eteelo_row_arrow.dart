import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// La flèche « → » d'une ligne qui s'ouvre (Tableau de bord v2.1, M4) : à
/// la souris, elle apparaît au survol en glissant de 4 px ; sans souris
/// (tablette, Q10), elle reste visible, l'action ne se cache pas.
class EteeloRowArrow extends StatelessWidget {
  final bool hovered;
  final Color color;

  const EteeloRowArrow({
    super.key,
    required this.hovered,
    this.color = AppColors.bleuArdoise,
  });

  @override
  Widget build(BuildContext context) {
    final mouse = RendererBinding.instance.mouseTracker.mouseIsConnected;
    final shown = hovered || !mouse;
    final motion = !MediaQuery.disableAnimationsOf(context);
    final duration = motion ? AppMotion.fast : Duration.zero;
    return ExcludeSemantics(
      child: AnimatedOpacity(
        opacity: shown ? 1 : 0,
        duration: duration,
        curve: AppMotion.outCurve,
        child: AnimatedSlide(
          offset: Offset(
            shown || !motion
                ? 0
                : -AppDimensions.rowArrowSlide / AppDimensions.rowArrowIcon,
            0,
          ),
          duration: duration,
          curve: AppMotion.outCurve,
          child: Icon(
            Icons.arrow_forward,
            size: AppDimensions.rowArrowIcon,
            color: color,
          ),
        ),
      ),
    );
  }
}
