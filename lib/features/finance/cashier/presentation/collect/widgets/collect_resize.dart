import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un bloc qui change de hauteur en douceur, posé d'un coup en mouvement
/// réduit (`AnimatedSize` ne supporte pas une durée nulle).
class CollectResize extends StatelessWidget {
  final Widget child;

  const CollectResize({super.key, required this.child});

  @override
  Widget build(BuildContext context) => etReduceMotion(context)
      ? child
      : AnimatedSize(
          duration: AppMotion.standard,
          curve: AppMotion.outCurve,
          alignment: Alignment.topCenter,
          child: child,
        );
}
