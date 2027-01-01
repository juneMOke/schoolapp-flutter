import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Le reflet qui balaie un bouton principal, encore et encore, tant que le
/// geste est possible (maquette Finances ▸ Encaisser, bouton « Encaisser »).
///
/// Entre deux passages, un simple minuteur : l'écran ne se redessine pas.
/// Mouvement réduit ou [enabled] faux : aucun reflet.
class EtShine extends StatefulWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final bool enabled;

  const EtShine({
    super.key,
    required this.child,
    required this.borderRadius,
    this.enabled = true,
  });

  @override
  State<EtShine> createState() => _EtShineState();
}

class _EtShineState extends State<EtShine> with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: AppMotion.shine,
  )..addStatusListener(_onStatus);
  Timer? _pause;

  bool get _plays => widget.enabled && !etReduceMotion(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(EtShine old) {
    super.didUpdateWidget(old);
    if (old.enabled != widget.enabled) _sync();
  }

  void _sync() {
    if (!_plays) {
      _pause?.cancel();
      _pause = null;
      _sweep.value = 0;
    } else if (!_sweep.isAnimating && _pause == null) {
      _sweep.forward(from: 0);
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _pause = Timer(AppMotion.shinePause, () {
      _pause = null;
      if (mounted && _plays) _sweep.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _pause?.cancel();
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      widget.child,
      Positioned.fill(
        child: IgnorePointer(
          child: ClipRRect(
            borderRadius: widget.borderRadius,
            child: AnimatedBuilder(
              animation: _sweep,
              builder: (context, _) {
                final t = _sweep.value;
                if (t == 0 || t == 1) return const SizedBox.shrink();
                return FractionalTranslation(
                  // De la gauche du bouton jusqu'au-delà de sa droite.
                  translation: Offset(-1 + 2 * AppMotion.inOut.transform(t), 0),
                  child: const FractionallySizedBox(
                    widthFactor: AppDimensions.motionShineWidth,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(-1, -0.3),
                          end: Alignment(1, 0.3),
                          colors: [
                            AppColors.motionShineClear,
                            AppColors.motionShine,
                            AppColors.motionShineClear,
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ],
  );
}
