import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// La colonne de droite, collée pendant qu'on fait défiler les étapes : elle
/// descend avec la page sans dépasser [columnKey], la rangée qui la porte.
class DocumentsSticky extends StatefulWidget {
  final GlobalKey columnKey;

  /// La largeur se pose ici, **sous** le décalage : une boîte autour de la
  /// colonne refuserait les appuis sur la partie descendue.
  final double width;
  final Widget child;

  const DocumentsSticky({
    super.key,
    required this.columnKey,
    required this.width,
    required this.child,
  });

  @override
  State<DocumentsSticky> createState() => _DocumentsStickyState();
}

class _DocumentsStickyState extends State<DocumentsSticky> {
  final _child = GlobalKey();

  double _shift(ScrollableState? scrollable) {
    final view = scrollable?.context.findRenderObject();
    final row = widget.columnKey.currentContext?.findRenderObject();
    final own = _child.currentContext?.findRenderObject();
    if (view is! RenderBox || row is! RenderBox || own is! RenderBox) return 0;
    if (!view.hasSize || !row.hasSize || !own.hasSize) return 0;
    final top = row.localToGlobal(Offset.zero, ancestor: view).dy;
    final room = row.size.height - own.size.height;
    if (room <= 0) return 0;
    const margin = AppDimensions.docStickyTop;
    // Plus haute que l'écran, elle se cale sur le bas : son bouton reste
    // atteignable.
    final spare = view.size.height - own.size.height - 2 * margin;
    return (margin - top + math.min(0, spare)).clamp(0.0, room);
  }

  @override
  Widget build(BuildContext context) {
    final scrollable = Scrollable.maybeOf(context);
    return AnimatedBuilder(
      animation: scrollable?.position ?? const AlwaysStoppedAnimation(0),
      child: SizedBox(key: _child, width: widget.width, child: widget.child),
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _shift(scrollable)),
        child: child,
      ),
    );
  }
}
