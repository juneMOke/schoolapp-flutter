import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un panneau qui apparaît quand il entre à l'écran : il monte en fondu, puis
/// ce qu'il anime lui-même — compteurs, jauges, barres, courbe — part de zéro
/// sous les yeux, et non hors champ pendant que la page attendait.
///
/// Pour cela, l'enfant est remonté (nouvelle clé) au moment où il apparaît :
/// jusque-là, il garde sa place, transparent. Il n'est remonté qu'une fois,
/// avant que l'utilisateur ait pu le toucher.
///
/// Les panneaux déjà à l'écran au premier affichage entrent en cascade, de
/// [AppMotion.stagger] par rang ([index]) ; ceux qu'on atteint en défilant
/// entrent aussitôt. Hors d'une zone qui défile, l'entrée a lieu au montage.
///
/// **L'état final est la base** : sous `MediaQuery.disableAnimations`, rien
/// n'est caché ni remonté.
class EteeloScrollReveal extends StatefulWidget {
  final int index;
  final Widget child;

  const EteeloScrollReveal({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<EteeloScrollReveal> createState() => _EteeloScrollRevealState();
}

class _EteeloScrollRevealState extends State<EteeloScrollReveal> {
  bool _revealed = false;
  bool _reduceMotion = false;
  bool _started = false;
  ScrollPosition? _position;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_reduceMotion) {
      _revealed = true;
      return;
    }
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_check);
    SchedulerBinding.instance.addPostFrameCallback((_) => _check(first: true));
  }

  /// Le haut du panneau est-il passé sous le bas de la zone visible ?
  bool _inView() {
    final box = context.findRenderObject();
    final scrollable = Scrollable.maybeOf(context);
    if (box is! RenderBox || !box.hasSize || scrollable == null) return true;
    final viewport = scrollable.context.findRenderObject();
    if (viewport is! RenderBox || !viewport.hasSize) return true;
    final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final bottom = top + box.size.height;
    return top < viewport.size.height && bottom > 0;
  }

  void _check({bool first = false}) {
    if (!mounted || _revealed || _timer != null || !_inView()) return;
    _position?.removeListener(_check);
    _position = null;
    final tempo = DashboardMotion.of(context);
    final delay = first
        ? tempo.panelLead + AppMotion.stagger * widget.index
        : Duration.zero;
    _timer = Timer(delay, () {
      if (mounted) setState(() => _revealed = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _position?.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion) return widget.child;
    if (!_revealed) {
      return Opacity(opacity: 0, child: IgnorePointer(child: widget.child));
    }
    final tempo = DashboardMotion.of(context);
    return EteeloEntrance(
      key: const ValueKey('revealed'),
      index: 0,
      duration: tempo.panel,
      offsetY: tempo.panelRise,
      curve: tempo.panelCurve,
      child: widget.child,
    );
  }
}
