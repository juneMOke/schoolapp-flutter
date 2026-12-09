import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';

/// Le survol d'un élément de la page (spec §4.7) : [builder] reçoit `true`
/// tant que le pointeur est dessus. Sans souris (tablette), il reste `false`.
class ResultsHover extends StatefulWidget {
  final Widget Function(BuildContext context, bool hovered) builder;

  const ResultsHover({super.key, required this.builder});

  @override
  State<ResultsHover> createState() => _ResultsHoverState();
}

class _ResultsHoverState extends State<ResultsHover> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: widget.builder(context, _hovered),
  );
}

/// Une carte qui se soulève avec une ombre au survol (podium, classe en
/// préparation). En « réduire les animations », elle ne bouge pas.
class ResultsLift extends StatelessWidget {
  final Widget child;
  final double radius;

  const ResultsLift({
    super.key,
    required this.child,
    this.radius = AppDimensions.rtbGroupRadius,
  });

  @override
  Widget build(BuildContext context) {
    final motion = resultsMotion(context);
    return ResultsHover(
      builder: (context, hovered) {
        final up = hovered && motion;
        return AnimatedContainer(
          duration: motion ? AppMotion.fast : Duration.zero,
          curve: AppMotion.outCurve,
          transform: Matrix4.translationValues(
            0,
            up ? -AppDimensions.rtbHoverLift : 0,
            0,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: up
                    ? AppColors.rtbHoverShadow
                    : AppColors.rtbHoverShadowNone,
                blurRadius: AppDimensions.rtbHoverShadowBlur,
                offset: const Offset(0, AppDimensions.rtbHoverShadowY),
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}

/// Un reflet qui passe une fois sur [child] après son entrée en cascade (la
/// carte du 1er). Rien en « réduire les animations ».
class ResultsShine extends StatefulWidget {
  final Widget child;
  final double radius;

  const ResultsShine({
    super.key,
    required this.child,
    this.radius = AppDimensions.rtbGroupRadius,
  });

  @override
  State<ResultsShine> createState() => _ResultsShineState();
}

class _ResultsShineState extends State<ResultsShine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: AppMotion.shine,
  );
  Timer? _timer;
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled || !resultsMotion(context)) return;
    _scheduled = true;
    final wait =
        AppMotion.stagger * EntranceRank.of(context) + AppMotion.entranceSlow;
    _timer = Timer(wait, () {
      if (mounted) _sweep.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    // La carte garde toute la place offerte (marche du podium étirée) :
    // une pile lâche la réduirait à son contenu.
    fit: StackFit.passthrough,
    children: [
      widget.child,
      Positioned.fill(
        child: IgnorePointer(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.radius),
            child: AnimatedBuilder(
              animation: _sweep,
              builder: (context, _) {
                final t = _sweep.value;
                if (t == 0 || t == 1) return const SizedBox.shrink();
                // Une bande claire en biais, de la gauche vers la droite.
                final x = -1.5 + 3 * t;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(x - 0.5, -1),
                      end: Alignment(x + 0.5, 1),
                      colors: const [
                        AppColors.rtbShineClear,
                        AppColors.rtbShine,
                        AppColors.rtbShineClear,
                      ],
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
