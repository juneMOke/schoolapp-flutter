import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Remonte [child] de [overlap] sur ce qui le précède dans une colonne, sans
/// laisser de vide dessous : la zone d'appui de 48 dp d'une petite heure passe
/// sur le nom, qui ne se touche pas, au lieu de grandir la ligne.
class PullUp extends SingleChildRenderObjectWidget {
  final double overlap;

  const PullUp({super.key, required this.overlap, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPullUp(overlap);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderPullUp).overlap = overlap;
}

class _RenderPullUp extends RenderShiftedBox {
  _RenderPullUp(this._overlap) : super(null);

  double _overlap;
  set overlap(double value) {
    if (value == _overlap) return;
    _overlap = value;
    markNeedsLayout();
  }

  Size _shorten(Size size, BoxConstraints constraints) => constraints.constrain(
    Size(size.width, math.max(0, size.height - _overlap)),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _shorten(child!.getDryLayout(constraints), constraints);

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    (child!.parentData! as BoxParentData).offset = Offset(0, -_overlap);
    size = _shorten(child!.size, constraints);
  }

  // La partie remontée est hors de cette boîte : elle se touche quand même.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      hitTestChildren(result, position: position);
}
