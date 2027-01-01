import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un bloc qui change de hauteur en douceur, posé d'un coup en mouvement
/// réduit.
///
/// À durée nulle, `AnimatedSize` se remet en page pendant sa propre mise en
/// page : une simple rotation lève une assertion. Ici il disparaît.
class EtResize extends StatelessWidget {
  final Duration duration;
  final Widget child;

  const EtResize({super.key, required this.duration, required this.child});

  @override
  Widget build(BuildContext context) => etReduceMotion(context)
      ? child
      : AnimatedSize(
          duration: duration,
          curve: AppMotion.outCurve,
          alignment: Alignment.topCenter,
          child: child,
        );
}
