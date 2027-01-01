import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// La règle commune « geste sur une ligne » (spec v2.1 §6.2) : la ligne
/// touchée s'éclaire de la couleur du geste puis s'estompe ; si elle quitte
/// la liste, elle glisse vers la droite et s'efface. Rien en « réduire les
/// animations » : l'état final, tout de suite.
bool _motion(BuildContext context) =>
    !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);

/// L'éclat d'une ligne : la teinte [color] posée sur [child], qui part après
/// [AppMotion.entrance] (le temps que la popin ou le dossier s'efface) et
/// s'estompe en [AppMotion.rowFlash]. Chaque nouveau [trigger] le rejoue ;
/// `color == null` : pas d'éclat. Le voile ne reçoit aucun clic.
class EteeloRowFlash extends StatefulWidget {
  final Color? color;
  final Object? trigger;
  final Widget child;

  const EteeloRowFlash({
    super.key,
    required this.color,
    required this.child,
    this.trigger,
  });

  @override
  State<EteeloRowFlash> createState() => _EteeloRowFlashState();
}

class _EteeloRowFlashState extends State<EteeloRowFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: AppMotion.rowFlash,
    value: 1,
  );
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _play();
  }

  @override
  void didUpdateWidget(covariant EteeloRowFlash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger ||
        (oldWidget.color == null) != (widget.color == null)) {
      _play();
    }
  }

  void _play() {
    _timer?.cancel();
    _fade.value = 1;
    if (widget.color == null || !_motion(context)) return;
    // Allumé tout de suite, il s'estompe après l'entrée.
    _fade.value = 0;
    _timer = Timer(AppMotion.entrance, () {
      if (mounted) _fade.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    if (color == null) return widget.child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _fade,
              builder: (context, _) {
                final t = AppMotion.gentleOut.transform(_fade.value);
                if (t >= 1) return const SizedBox.shrink();
                return ColoredBox(
                  color: color.withValues(
                    alpha: AppDimensions.rowFlashOpacity * (1 - t),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Une ligne qui quitte la liste (Q12) : tant que [leaving] est vrai, elle
/// glisse de 28 px vers la droite en s'effaçant, en [AppMotion.rowLeave],
/// et ne reçoit plus aucun clic.
class EteeloRowLeave extends StatelessWidget {
  final bool leaving;
  final Widget child;

  const EteeloRowLeave({super.key, required this.leaving, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!leaving) return child;
    if (!_motion(context)) return IgnorePointer(child: child);
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: AppMotion.rowLeave,
        curve: AppMotion.inCurve,
        child: child,
        builder: (context, t, child) => Opacity(
          opacity: 1 - t,
          child: Transform.translate(
            offset: Offset(AppDimensions.rowLeaveSlide * t, 0),
            child: child,
          ),
        ),
      ),
    );
  }
}
