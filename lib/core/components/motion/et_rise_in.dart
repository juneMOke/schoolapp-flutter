import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un bloc qui monte (ou glisse) en apparaissant, après [delay].
///
/// Maquette : `rtbRise` (16 px), `pc-up` (14 px), `fcp-in` (10 px),
/// `itbRowIn` (−6 px : il descend), `pdIn` (18 px et échelle 0,99).
/// [offset] est le décalage de départ : (0, 16) monte de 16 ; (0, −6)
/// descend de 6 ; (28, 0) vient de la droite.
class EtRiseIn extends StatefulWidget {
  const EtRiseIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.emphasis,
    this.offset = const Offset(0, AppDimensions.motionRiseBlock),
    this.fromScale = 1,
    this.curve = AppMotion.spring,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final double fromScale;
  final Curve curve;

  @override
  State<EtRiseIn> createState() => _EtRiseInState();
}

class _EtRiseInState extends State<EtRiseIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: widget.curve,
  );
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (etReduceMotion(context)) {
      _c.value = 1;
    } else if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    child: widget.child,
    builder: (context, child) {
      final t = _a.value;
      return Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: widget.offset * (1 - t),
          child: widget.fromScale == 1
              ? child
              : Transform.scale(
                  scale: widget.fromScale + (1 - widget.fromScale) * t,
                  child: child,
                ),
        ),
      );
    },
  );
}

/// Une cascade : chaque enfant dans un [EtRiseIn] décalé. Lignes : pas de
/// [AppMotion.cascadeStep], au plus [AppMotion.cascadeMaxSteps] décalées ;
/// panneaux : passer `step: AppMotion.panelStep`.
List<Widget> etCascade(
  List<Widget> children, {
  Duration step = AppMotion.cascadeStep,
  int maxSteps = AppMotion.cascadeMaxSteps,
  Duration initialDelay = Duration.zero,
  Duration duration = AppMotion.emphasis,
  Offset offset = const Offset(0, AppDimensions.motionRiseBlock),
}) => [
  for (var i = 0; i < children.length; i++)
    EtRiseIn(
      key: children[i].key,
      delay: initialDelay + etCascadeDelay(i, step: step, maxSteps: maxSteps),
      duration: duration,
      offset: offset,
      child: children[i],
    ),
];
