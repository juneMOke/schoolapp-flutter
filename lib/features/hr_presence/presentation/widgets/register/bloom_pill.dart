import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// Le fond du statut choisi : il éclot à sa couleur, et s'efface quand on en
/// choisit un autre. Posé d'emblée à l'ouverture et en mouvement réduit.
class BloomPill extends StatefulWidget {
  final bool active;
  final Color color;
  final Widget child;

  const BloomPill({
    super.key,
    required this.active,
    required this.color,
    required this.child,
  });

  @override
  State<BloomPill> createState() => _BloomPillState();
}

class _BloomPillState extends State<BloomPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run;

  @override
  void initState() {
    super.initState();
    _run = AnimationController(
      vsync: this,
      duration: AppMotion.hrPresRegPill,
      reverseDuration: AppMotion.micro,
      value: widget.active ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(BloomPill old) {
    super.didUpdateWidget(old);
    if (old.active == widget.active) return;
    if (etReduceMotion(context)) {
      _run.value = widget.active ? 1 : 0;
    } else {
      widget.active ? _run.forward() : _run.reverse();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppDimensions.minTouchTarget),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _run,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: AppRadius.brSm,
                boxShadow: AppElevation.shadowCard,
              ),
            ),
            builder: (context, fill) => Opacity(
              opacity: _run.value,
              child: Transform.scale(
                // Il s'efface sur place : seule l'éclosion grandit.
                scale: widget.active
                    ? AppDimensions.hrPresRegBloomFrom +
                          (1 - AppDimensions.hrPresRegBloomFrom) *
                              AppMotion.overshoot.transform(_run.value)
                    : 1,
                child: fill,
              ),
            ),
          ),
        ),
        widget.child,
      ],
    ),
  );
}
