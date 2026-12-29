import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Une barre qui reste collée en haut de la page pendant qu'elle défile.
///
/// La page défile dans un `SingleChildScrollView` (`AppPageBackground`) : pas
/// de sliver à épingler. La barre garde sa place dans la colonne et se
/// redessine plus bas, d'autant que le défilement l'a fait sortir. Elle doit
/// être peinte APRÈS ce qu'elle recouvre.
class CalendarStickyBar extends StatelessWidget {
  final bool enabled;
  final Widget child;

  const CalendarStickyBar({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) => _StickyShift(
    scrollable: enabled ? Scrollable.maybeOf(context) : null,
    child: child,
  );
}

class _StickyShift extends SingleChildRenderObjectWidget {
  final ScrollableState? scrollable;

  const _StickyShift({required this.scrollable, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStickyShift(scrollable);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderStickyShift renderObject,
  ) => renderObject.scrollable = scrollable;
}

class _RenderStickyShift extends RenderProxyBox {
  _RenderStickyShift(this._scrollable);

  ScrollableState? _scrollable;
  ScrollPosition? _position;

  set scrollable(ScrollableState? value) {
    if (value == _scrollable && value?.position == _position) return;
    _scrollable = value;
    if (attached) _listen();
    markNeedsPaint();
  }

  void _listen() {
    _position?.removeListener(_moved);
    _position = _scrollable?.position;
    _position?.addListener(_moved);
  }

  void _moved() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _listen();
  }

  @override
  void detach() {
    _position?.removeListener(_moved);
    _position = null;
    super.detach();
  }

  /// De combien la barre descend pour rester visible.
  double get _shift {
    final scrollable = _scrollable;
    if (scrollable == null || !scrollable.mounted || !hasSize) return 0;
    final viewport = scrollable.context.findRenderObject();
    final column = parent;
    if (viewport is! RenderBox || column is! RenderBox) return 0;
    // Depuis le parent : la transformée de la barre dépend de ce calcul.
    final place = (parentData! as BoxParentData).offset;
    final top = column.localToGlobal(place, ancestor: viewport).dy;
    final room = column.size.height - place.dy - size.height;
    return math.max(0, math.min(AppSpacing.sm - top, room));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      super.paint(context, offset + Offset(0, _shift));

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      super.hitTest(result, position: position - Offset(0, _shift));

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) =>
      transform.translateByDouble(0, _shift, 0, 1);
}
