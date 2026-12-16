import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Le mouvement de l'écran de fin (maquette, vidéo de recette du 16/12) :
/// la carte entre en fondu en grandissant un peu, la coche saute puis un
/// anneau pulse autour d'elle tant que l'écran est ouvert. Rien en « réduire
/// les animations ».
class AssistantDoneHeroEntrance extends StatelessWidget {
  final Widget child;

  const AssistantDoneHeroEntrance({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!resultsMotion(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.stepIn,
      curve: AppMotion.outCurve,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(
          scale:
              AppDimensions.asstDoneHeroStartScale +
              (1 - AppDimensions.asstDoneHeroStartScale) * t,
          child: child,
        ),
      ),
    );
  }
}

/// La coche qui saute, entourée d'un anneau qui s'élargit et s'efface, en
/// boucle.
class AssistantDoneBadgeMotion extends StatefulWidget {
  final Color ringColor;
  final Widget child;

  const AssistantDoneBadgeMotion({
    super.key,
    required this.ringColor,
    required this.child,
  });

  @override
  State<AssistantDoneBadgeMotion> createState() =>
      _AssistantDoneBadgeMotionState();
}

class _AssistantDoneBadgeMotionState extends State<AssistantDoneBadgeMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: AppMotion.pulse,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (resultsMotion(context)) {
      if (!_ring.isAnimating) _ring.repeat();
    } else {
      _ring.stop();
    }
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!resultsMotion(context)) return widget.child;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        AnimatedBuilder(
          animation: _ring,
          builder: (context, _) {
            final t = AppMotion.outCurve.transform(_ring.value);
            return Transform.scale(
              scale: 1 + AppDimensions.asstDoneRingGrowth * t,
              child: Container(
                width: AppDimensions.asstDoneBadge,
                height: AppDimensions.asstDoneBadge,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.ringColor.withValues(alpha: 1 - t),
                    width: AppDimensions.asstDoneRingWidth,
                  ),
                ),
              ),
            );
          },
        ),
        ResultsPop(child: widget.child),
      ],
    );
  }
}
