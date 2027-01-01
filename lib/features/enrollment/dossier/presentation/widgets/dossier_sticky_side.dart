import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';

/// La colonne latérale « collée en haut » (§4.1) : elle suit le défilement
/// sans quitter la rangée des sections ([rowKey]).
class DossierStickySide extends StatefulWidget {
  final ScrollController controller;
  final GlobalKey rowKey;
  final Widget child;

  const DossierStickySide({
    super.key,
    required this.controller,
    required this.rowKey,
    required this.child,
  });

  @override
  State<DossierStickySide> createState() => _DossierStickySideState();
}

class _DossierStickySideState extends State<DossierStickySide> {
  double _dy = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant DossierStickySide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onScroll);
      widget.controller.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final box = context.findRenderObject() as RenderBox?;
    final row = widget.rowKey.currentContext?.findRenderObject() as RenderBox?;
    final viewport = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (box == null || row == null || viewport is! RenderBox) return;
    if (!box.attached || !row.attached) return;
    final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final room = row.size.height - box.size.height;
    final dy = (PdDim.blockGap - top).clamp(0.0, room < 0 ? 0.0 : room);
    if (dy != _dy) setState(() => _dy = dy);
  }

  @override
  Widget build(BuildContext context) =>
      Transform.translate(offset: Offset(0, _dy), child: widget.child);
}
