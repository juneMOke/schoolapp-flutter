import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Deux blocs de part et d'autre d'un rang ; s'ils n'y tiennent pas, le
/// second passe dessous et reste à droite (un `Wrap` le mettrait à gauche).
class ExpenseSplitWrap extends MultiChildRenderObjectWidget {
  final double spacing;
  final double runSpacing;

  ExpenseSplitWrap({
    super.key,
    required Widget start,
    required Widget end,
    required this.spacing,
    required this.runSpacing,
  }) : super(children: [start, end]);

  @override
  RenderExpenseSplitWrap createRenderObject(BuildContext context) =>
      RenderExpenseSplitWrap(spacing, runSpacing);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderExpenseSplitWrap renderObject,
  ) => renderObject.update(spacing, runSpacing);
}

class _SplitParent extends ContainerBoxParentData<RenderBox> {}

class RenderExpenseSplitWrap extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SplitParent>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SplitParent> {
  RenderExpenseSplitWrap(this._spacing, this._runSpacing);

  double _spacing;
  double _runSpacing;

  void update(double spacing, double runSpacing) {
    if (spacing == _spacing && runSpacing == _runSpacing) return;
    _spacing = spacing;
    _runSpacing = runSpacing;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SplitParent) child.parentData = _SplitParent();
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    firstChild!.getMinIntrinsicWidth(height),
    lastChild!.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild!.getMaxIntrinsicWidth(height) +
      _spacing +
      lastChild!.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  bool _fits(Size a, Size b, double width) =>
      a.width + _spacing + b.width <= width;

  double _heightOf(Size a, Size b, bool fits) =>
      fits ? math.max(a.height, b.height) : a.height + _runSpacing + b.height;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    final a = firstChild!.getDryLayout(loose);
    final b = lastChild!.getDryLayout(loose);
    return constraints.constrain(
      Size(
        constraints.maxWidth,
        _heightOf(a, b, _fits(a, b, constraints.maxWidth)),
      ),
    );
  }

  @override
  void performLayout() {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    final a = firstChild!, b = lastChild!;
    a.layout(loose, parentUsesSize: true);
    b.layout(loose, parentUsesSize: true);
    final fits = _fits(a.size, b.size, constraints.maxWidth);
    final height = _heightOf(a.size, b.size, fits);
    size = constraints.constrain(Size(constraints.maxWidth, height));
    final right = size.width - b.size.width;
    (a.parentData! as _SplitParent).offset = Offset(
      0,
      fits ? (height - a.size.height) / 2 : 0,
    );
    (b.parentData! as _SplitParent).offset = Offset(
      right,
      fits ? (height - b.size.height) / 2 : a.size.height + _runSpacing,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
