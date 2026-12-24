import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Le catalogue et, à sa droite, le panier qui reste collé en haut au
/// défilement. Une seule copie du panier : ses champs gardent leur saisie (le
/// cadre collant du socle en monte deux, fait pour des en-têtes sans état).
class PosSidePane extends StatefulWidget {
  final Widget child;
  final Widget pane;
  final double paneWidth;

  const PosSidePane({
    super.key,
    required this.child,
    required this.pane,
    required this.paneWidth,
  });

  @override
  State<PosSidePane> createState() => _PosSidePaneState();
}

class _PosSidePaneState extends State<PosSidePane> {
  final _row = GlobalKey();
  final _pane = GlobalKey();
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
    final row = _row.currentContext?.findRenderObject();
    final pane = _pane.currentContext?.findRenderObject();
    final position = _position;
    if (row is! RenderBox || pane is! RenderBox || position == null) return;
    if (!row.hasSize || !pane.hasSize) return;
    final viewport = RenderAbstractViewport.maybeOf(row);
    if (viewport == null) return;
    // Ce qui a défilé au-delà du haut de la rangée.
    final passed =
        position.pixels -
        viewport.getOffsetToReveal(row, 0).offset +
        AppSpacing.lg;
    final room = math.max(0.0, row.size.height - pane.size.height);
    _dy.value = passed.clamp(0.0, room);
  }

  @override
  Widget build(BuildContext context) {
    // Les hauteurs changent avec le panier et les filtres.
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
    return Row(
      key: _row,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: widget.child),
        const SizedBox(width: AppSpacing.lg),
        // Le décalage enveloppe la largeur : les appuis suivent le panneau.
        ValueListenableBuilder<double>(
          valueListenable: _dy,
          child: SizedBox(
            key: _pane,
            width: widget.paneWidth,
            child: widget.pane,
          ),
          builder: (context, dy, child) =>
              Transform.translate(offset: Offset(0, dy), child: child),
        ),
      ],
    );
  }
}
