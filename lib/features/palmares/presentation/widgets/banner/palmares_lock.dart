import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Le cadenas d'un palmarès définitif (M3) : il tombe en tournant, oscille
/// et se pose. Fixe en « réduire les animations ».
class PalmaresLock extends StatefulWidget {
  final Widget child;

  const PalmaresLock({super.key, required this.child});

  @override
  State<PalmaresLock> createState() => _PalmaresLockState();
}

class _PalmaresLockState extends State<PalmaresLock>
    with SingleTickerProviderStateMixin {
  static const _tilt = -12 * math.pi / 180;
  static const _swing = 4 * math.pi / 180;

  late final AnimationController _fall = AnimationController(
    vsync: this,
    duration: AppMotion.travel,
  );
  late final Animation<double> _angle = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: _tilt, end: _swing),
      weight: 60,
    ),
    TweenSequenceItem(tween: Tween(begin: _swing, end: 0), weight: 40),
  ]).animate(CurvedAnimation(parent: _fall, curve: AppMotion.spring));
  late final Animation<double> _drop = CurvedAnimation(
    parent: _fall,
    curve: AppMotion.overshoot,
  );
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!resultsMotion(context)) {
      _fall.value = 1;
      return;
    }
    _timer = Timer(AppMotion.rowLeave, () {
      if (mounted) _fall.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fall.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _fall,
    child: widget.child,
    builder: (context, child) => Opacity(
      opacity: _drop.value.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, -AppDimensions.rpvLockFall * (1 - _drop.value)),
        child: Transform.rotate(angle: _angle.value, child: child),
      ),
    ),
  );
}
