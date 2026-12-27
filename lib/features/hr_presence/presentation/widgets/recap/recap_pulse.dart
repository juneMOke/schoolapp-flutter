import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Le halo or de l'étape en cours, en boucle ; rien en mouvement réduit.
class RecapPulse extends StatefulWidget {
  final bool active;
  final Widget child;

  const RecapPulse({super.key, required this.active, required this.child});

  @override
  State<RecapPulse> createState() => _RecapPulseState();
}

class _RecapPulseState extends State<RecapPulse>
    with SingleTickerProviderStateMixin {
  static const double _opacity = 0.45;
  late final AnimationController _loop;

  @override
  void initState() {
    super.initState();
    _loop = AnimationController(vsync: this, duration: AppMotion.pulse);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(RecapPulse old) {
    super.didUpdateWidget(old);
    _follow();
  }

  void _follow() {
    final play = widget.active && !etReduceMotion(context);
    if (play && !_loop.isAnimating) _loop.repeat();
    if (!play) {
      _loop
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _loop,
    child: widget.child,
    builder: (context, child) => DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: _loop.isAnimating
            ? [
                BoxShadow(
                  color: AppColors.orDoux.withValues(
                    alpha: _opacity * (1 - _loop.value),
                  ),
                  spreadRadius: AppDimensions.hrPresRecapStepHalo * _loop.value,
                ),
              ]
            : const [],
      ),
      child: child,
    ),
  );
}
