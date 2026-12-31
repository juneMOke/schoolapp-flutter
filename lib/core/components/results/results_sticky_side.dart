import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Une colonne de gauche qui reste à l'écran pendant que la page défile (la
/// liste des cours de la saisie), à côté d'un contenu plus long. Plus haute
/// que l'écran, elle défile jusqu'à montrer son bas.
class ResultsStickySide extends StatefulWidget {
  final Widget side;
  final double sideWidth;
  final double gap;

  /// L'écart gardé avec le haut de l'écran.
  final double top;

  /// La colonne se pose à la fin de la ligne (une simulation à droite) ; faux
  /// par défaut, au début.
  final bool atEnd;
  final Widget child;

  const ResultsStickySide({
    super.key,
    required this.side,
    required this.sideWidth,
    required this.gap,
    required this.child,
    this.top = 0,
    this.atEnd = false,
  });

  @override
  State<ResultsStickySide> createState() => _ResultsStickySideState();
}

class _ResultsStickySideState extends State<ResultsStickySide> {
  final _frame = GlobalKey();
  final _side = GlobalKey();
  final _dy = ValueNotifier<double>(0);
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position == _position) return;
    _position?.removeListener(_follow);
    _position = position?..addListener(_follow);
  }

  @override
  void dispose() {
    _position?.removeListener(_follow);
    _dy.dispose();
    super.dispose();
  }

  void _follow() {
    if (!mounted) return;
    final frame = _frame.currentContext?.findRenderObject();
    final side = _side.currentContext?.findRenderObject();
    final viewport = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (frame is! RenderBox || side is! RenderBox || viewport is! RenderBox) {
      return;
    }
    final top = math.min(
      widget.top,
      viewport.size.height - side.size.height - widget.top,
    );
    final wanted =
        top - frame.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final room = math.max(0.0, frame.size.height - side.size.height);
    _dy.value = wanted.clamp(0.0, room);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
    final side = ValueListenableBuilder<double>(
      valueListenable: _dy,
      builder: (context, dy, child) =>
          Transform.translate(offset: Offset(0, dy), child: child),
      child: SizedBox(key: _side, width: widget.sideWidth, child: widget.side),
    );
    return Row(
      key: _frame,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.atEnd) ...[side, SizedBox(width: widget.gap)],
        Expanded(child: widget.child),
        if (widget.atEnd) ...[SizedBox(width: widget.gap), side],
      ],
    );
  }
}
