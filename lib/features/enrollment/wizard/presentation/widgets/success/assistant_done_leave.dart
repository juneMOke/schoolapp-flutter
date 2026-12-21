import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// M13 : l'écran de fin part de 48 px vers la gauche en s'effaçant, puis
/// l'assistant vierge s'ouvre. Mouvement réduit : départ direct.
class AssistantDoneLeave extends StatefulWidget {
  final Widget child;

  const AssistantDoneLeave({super.key, required this.child});

  /// Joue la sortie de l'écran de fin qui contient [context], puis rend la
  /// main (immédiatement s'il n'y en a pas).
  static Future<void> play(BuildContext context) =>
      context.findAncestorStateOfType<_AssistantDoneLeaveState>()?._play() ??
      Future.value();

  @override
  State<AssistantDoneLeave> createState() => _AssistantDoneLeaveState();
}

class _AssistantDoneLeaveState extends State<AssistantDoneLeave>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.screenLeave,
  );

  Future<void> _play() async {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return;
    await _controller.forward().orCancel.catchError((_) {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final t = AppMotion.leaveCurve.transform(_controller.value);
      return Opacity(
        opacity: 1 - t,
        child: Transform.translate(
          offset: Offset(-AppDimensions.asstDoneLeaveShift * t, 0),
          child: child,
        ),
      );
    },
  );
}
