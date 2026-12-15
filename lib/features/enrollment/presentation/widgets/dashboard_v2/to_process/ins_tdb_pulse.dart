import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// L'icône qui pulse quand la date du passage approche (A9) : un halo qui
/// s'étend et s'efface, en boucle. Rien en « réduire les animations ».
class InsTdbPulse extends StatefulWidget {
  final bool active;
  final Color color;
  final Widget child;

  const InsTdbPulse({
    super.key,
    required this.active,
    required this.color,
    required this.child,
  });

  @override
  State<InsTdbPulse> createState() => _InsTdbPulseState();
}

class _InsTdbPulseState extends State<InsTdbPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.pulse,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant InsTdbPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final run = widget.active && resultsMotion(context);
    if (run && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!run && _controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.brSm,
            boxShadow: _controller.isAnimating
                ? [
                    BoxShadow(
                      color: widget.color.withValues(
                        alpha: AppDimensions.insTdbPulseAlpha * (1 - t),
                      ),
                      spreadRadius: AppDimensions.insTdbPulseSpread * t,
                    ),
                  ]
                : null,
          ),
          child: child,
        );
      },
    );
  }
}
