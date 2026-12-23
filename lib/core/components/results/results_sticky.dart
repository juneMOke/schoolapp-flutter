import 'package:flutter/material.dart';

/// Un bandeau qui reste en haut de l'écran tant que son cadre est visible
/// (le ruban des statistiques de la saisie, S15), dans une page qui défile
/// d'un seul tenant.
///
/// Le contenu est bâti par [builder] autour d'une place réservée
/// (`slot`) : le bandeau y a sa taille, mais il est peint au-dessus du reste
/// du cadre, décalé vers le bas d'autant que la page a défilé — sans quitter
/// son cadre. Les lignes qui suivent passent donc dessous.
class ResultsStickyFrame extends StatefulWidget {
  final Widget sticky;
  final Widget Function(BuildContext context, Widget slot) builder;

  /// L'écart gardé avec le haut de l'écran.
  final double top;

  const ResultsStickyFrame({
    super.key,
    required this.sticky,
    required this.builder,
    this.top = 0,
  });

  @override
  State<ResultsStickyFrame> createState() => _ResultsStickyFrameState();
}

class _ResultsStickyFrameState extends State<ResultsStickyFrame> {
  final _frameKey = GlobalKey();
  final _slotKey = GlobalKey();
  ScrollPosition? _position;
  Rect? _slot;
  final _dy = ValueNotifier<double>(0);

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

  RenderBox? _box(GlobalKey key) {
    final object = key.currentContext?.findRenderObject();
    return object is RenderBox && object.hasSize ? object : null;
  }

  /// La place réservée, dans le cadre ; puis le décalage qui la garde en
  /// haut de l'écran.
  void _measure() {
    if (!mounted) return;
    final frame = _box(_frameKey);
    final slot = _box(_slotKey);
    if (frame == null || slot == null) return;
    final rect = slot.localToGlobal(Offset.zero, ancestor: frame) & slot.size;
    _dy.value = _offset(frame, rect);
    if (rect != _slot) setState(() => _slot = rect);
  }

  double _offset(RenderBox frame, Rect slot) {
    final viewport = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (viewport is! RenderBox || !viewport.attached) return 0;
    final frameTop = frame.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final wanted = widget.top - (frameTop + slot.top);
    final room = frame.size.height - slot.bottom;
    return wanted.clamp(0, room < 0 ? 0 : room).toDouble();
  }

  void _follow() {
    final frame = _box(_frameKey);
    final slot = _slot;
    if (frame == null || slot == null) return;
    _dy.value = _offset(frame, slot);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final slot = _slot;
    return Stack(
      key: _frameKey,
      clipBehavior: Clip.none,
      children: [
        widget.builder(
          context,
          KeyedSubtree(
            key: _slotKey,
            child: ExcludeSemantics(
              child: Visibility(
                visible: false,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: TickerMode(enabled: false, child: widget.sticky),
              ),
            ),
          ),
        ),
        if (slot != null)
          // Seul le bandeau suit le défilement : les lignes ne se rebâtissent
          // pas à chaque pixel.
          ValueListenableBuilder<double>(
            valueListenable: _dy,
            child: widget.sticky,
            builder: (context, dy, child) => Positioned(
              left: slot.left,
              top: slot.top + dy,
              width: slot.width,
              child: child!,
            ),
          ),
      ],
    );
  }
}
