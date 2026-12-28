import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// La ligne de l'élève cherché : amenée à l'écran, éclairée d'or le temps de
/// la voir. En mouvement réduit, l'or reste, sans s'estomper.
class RosterGlow extends StatefulWidget {
  final Widget child;

  const RosterGlow({super.key, required this.child});

  @override
  State<RosterGlow> createState() => _RosterGlowState();
}

class _RosterGlowState extends State<RosterGlow> {
  @override
  void initState() {
    super.initState();
    // Après le glissement de la classe : sa hauteur n'est stable qu'alors.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.4,
        duration: etReduceMotion(context) ? Duration.zero : AppMotion.layout,
        curve: AppMotion.glide,
      );
    });
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      Positioned.fill(
        child: IgnorePointer(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: etReduceMotion(context) ? 1 : 0),
            duration: etReduceMotion(context)
                ? Duration.zero
                : AppMotion.docRowFlash,
            curve: AppMotion.inCurve,
            builder: (context, t, _) => ColoredBox(
              color: AppColors.orDoux.withValues(
                alpha: AppDimensions.clsListGlow * t,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
