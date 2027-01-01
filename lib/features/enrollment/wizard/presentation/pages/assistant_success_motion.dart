import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';

/// Le cercle vert rebondit (0,4 → 1,12 → 1, 550 ms) ; un anneau vert
/// s'élargit (×1,9) et s'efface, deux fois, à partir de 350 ms. En
/// mouvement réduit : cercle en place, pas d'anneau.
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
    with TickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: AppMotion.trackFill,
  );
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: AppMotion.ringPulse,
  );
  Timer? _timer;
  int _rings = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!assistantMotion(context)) {
      _pop.value = 1;
      return;
    }
    _pop.forward();
    _ring.addStatusListener((s) {
      if (s == AnimationStatus.completed && ++_rings < 2) {
        _ring.forward(from: 0);
      }
    });
    _timer = Timer(AppMotion.doneRing, () {
      if (mounted) _ring.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pop.dispose();
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    clipBehavior: Clip.none,
    children: [
      AnimatedBuilder(
        animation: _ring,
        builder: (context, _) {
          if (!_ring.isAnimating) return const SizedBox.shrink();
          final t = AppMotion.outCurve.transform(_ring.value);
          return Transform.scale(
            scale: 1 + (AppDimensions.asstRingScale - 1) * t,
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
      AnimatedBuilder(
        animation: _pop,
        child: widget.child,
        builder: (context, child) => Transform.scale(
          scale:
              AppDimensions.asstStepPopFrom +
              (1 - AppDimensions.asstStepPopFrom) *
                  AppMotion.overshoot.transform(_pop.value),
          child: child,
        ),
      ),
    ],
  );
}

/// Q18 : « Inscription confirmée · nom · matricule » est annoncé aux
/// lecteurs d'écran à l'arrivée sur l'écran de fin.
class AssistantDoneAnnouncer extends StatefulWidget {
  final String message;
  final Widget child;

  const AssistantDoneAnnouncer({
    super.key,
    required this.message,
    required this.child,
  });

  @override
  State<AssistantDoneAnnouncer> createState() => _AssistantDoneAnnouncerState();
}

class _AssistantDoneAnnouncerState extends State<AssistantDoneAnnouncer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SemanticsService.sendAnnouncement(
        View.of(context),
        widget.message,
        Directionality.of(context),
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
