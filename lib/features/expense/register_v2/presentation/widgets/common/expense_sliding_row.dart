import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Des onglets à leur largeur, et un fond qui glisse de l'un à l'autre.
/// [position] est le rang du fond, entre deux onglets pendant le trajet.
/// Le premier enfant est ce fond, les autres sont les onglets.
class ExpenseSlidingRow extends MultiChildRenderObjectWidget {
  final double position;
  final double pillHeight;

  /// Les onglets se partagent toute la largeur offerte, à parts égales.
  final bool fill;

  ExpenseSlidingRow({
    super.key,
    required Widget pill,
    required List<Widget> tabs,
    required this.position,
    required this.pillHeight,
    required this.fill,
  }) : super(children: [pill, ...tabs]);

  @override
  RenderExpenseSlidingRow createRenderObject(BuildContext context) =>
      RenderExpenseSlidingRow(position, pillHeight, fill);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderExpenseSlidingRow renderObject,
  ) => renderObject.update(position, pillHeight, fill);
}

class _Slot extends ContainerBoxParentData<RenderBox> {}

class RenderExpenseSlidingRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot> {
  RenderExpenseSlidingRow(this._position, this._pillHeight, this._fill);

  double _position;
  double _pillHeight;
  bool _fill;

  void update(double position, double pillHeight, bool fill) {
    if (position == _position && pillHeight == _pillHeight && fill == _fill) {
      return;
    }
    _position = position;
    _pillHeight = pillHeight;
    _fill = fill;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  Iterable<RenderBox> get _tabs sync* {
    var child = childAfter(firstChild!);
    while (child != null) {
      yield child;
      child = childAfter(child);
    }
  }

  /// Leur largeur ; serrés, ils cèdent tous dans la même proportion.
  List<double> _widths(double max) {
    final natural = [
      for (final tab in _tabs) tab.getMaxIntrinsicWidth(double.infinity),
    ];
    final sum = natural.fold(0.0, (a, b) => a + b);
    if (!max.isFinite || (!_fill && sum <= max)) return natural;
    final equal = max / natural.length;
    if (_fill && natural.every((w) => w <= equal)) {
      return [for (final _ in natural) equal];
    }
    return [for (final w in natural) w * max / sum];
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _widths(double.infinity).fold(0.0, (a, b) => a + b);

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);

  double _heightAt(double width) {
    final widths = _widths(width);
    return [
      for (final (i, tab) in _tabs.indexed)
        tab.getMaxIntrinsicHeight(widths[i]),
    ].fold(0.0, math.max);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      _widths(constraints.maxWidth).fold(0.0, (a, b) => a + b),
      _heightAt(constraints.maxWidth),
    ),
  );

  @override
  void performLayout() {
    final widths = _widths(constraints.maxWidth);
    final height = _heightAt(constraints.maxWidth);
    final starts = <double>[];
    var x = 0.0;
    for (final (i, tab) in _tabs.indexed) {
      starts.add(x);
      tab.layout(BoxConstraints.tightFor(width: widths[i], height: height));
      (tab.parentData! as _Slot).offset = Offset(x, 0);
      x += widths[i];
    }
    size = constraints.constrain(Size(x, height));
    final pill = firstChild!;
    if (_position < 0) {
      pill.layout(BoxConstraints.tight(Size.zero));
      return;
    }
    final at = _position.clamp(0.0, widths.length - 1.0);
    final from = at.floor();
    final to = at.ceil();
    final t = at - from;
    pill.layout(
      BoxConstraints.tightFor(
        width: lerpDouble(widths[from], widths[to], t),
        height: _pillHeight,
      ),
    );
    (pill.parentData! as _Slot).offset = Offset(
      lerpDouble(starts[from], starts[to], t)!,
      (height - _pillHeight) / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
