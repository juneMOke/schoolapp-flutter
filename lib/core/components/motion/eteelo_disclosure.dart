import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un panneau qui s'ouvre et se referme en hauteur ([AppMotion.disclose]) :
/// fermé, son contenu reste monté le temps de se replier, puis disparaît.
/// En « réduire les animations », ouvert ou fermé aussitôt.
class EteeloDisclosure extends StatefulWidget {
  final bool open;
  final Widget child;

  /// [AppMotion.disclose] par défaut.
  final Duration duration;

  const EteeloDisclosure({
    super.key,
    required this.open,
    required this.child,
    this.duration = AppMotion.disclose,
  });

  @override
  State<EteeloDisclosure> createState() => _EteeloDisclosureState();
}

class _EteeloDisclosureState extends State<EteeloDisclosure>
    with SingleTickerProviderStateMixin {
  late final AnimationController _size = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: widget.open ? 1 : 0,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _size,
    curve: AppMotion.glide,
    reverseCurve: AppMotion.inCurve,
  );

  @override
  void didUpdateWidget(covariant EteeloDisclosure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.open == widget.open) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _size.value = widget.open ? 1 : 0;
    } else if (widget.open) {
      _size.forward();
    } else {
      _size.reverse();
    }
  }

  @override
  void dispose() {
    _size.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _size,
    child: widget.child,
    builder: (context, child) {
      if (_size.isDismissed) return const SizedBox.shrink();
      return ClipRect(
        child: Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: _curve.value,
          child: Opacity(opacity: _curve.value.clamp(0.0, 1.0), child: child),
        ),
      );
    },
  );
}
