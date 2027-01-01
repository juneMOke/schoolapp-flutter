import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Une rangée dont les enfants prennent tous la hauteur du plus haut, sans
/// mesure intrinsèque : chacun est d'abord posé librement, puis reposé à la
/// hauteur commune. Là où `IntrinsicHeight` échoue — un enfant qui contient
/// un `LayoutBuilder` refuse les dimensions intrinsèques.
///
/// La largeur se partage selon [flexes] (un poids par enfant), avec [gap]
/// entre deux enfants. La rangée exige une largeur bornée.
class EqualHeightRow extends MultiChildRenderObjectWidget {
  final List<int> flexes;
  final double gap;

  const EqualHeightRow({
    super.key,
    required super.children,
    required this.flexes,
    this.gap = 0,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderEqualHeightRow(flexes: flexes, gap: gap);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderEqualHeightRow renderObject,
  ) {
    renderObject
      ..flexes = flexes
      ..gap = gap;
  }
}

class EqualHeightParentData extends ContainerBoxParentData<RenderBox> {}

class RenderEqualHeightRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, EqualHeightParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, EqualHeightParentData> {
  RenderEqualHeightRow({required List<int> flexes, required double gap})
    : _flexes = flexes,
      _gap = gap;

  List<int> _flexes;
  set flexes(List<int> value) {
    if (listEquals(value, _flexes)) return;
    _flexes = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! EqualHeightParentData) {
      child.parentData = EqualHeightParentData();
    }
  }

  List<double> _widths(double width) {
    final total = _flexes.fold<int>(0, (a, b) => a + b);
    final free = math.max(0.0, width - _gap * (_flexes.length - 1));
    return [for (final f in _flexes) total == 0 ? 0.0 : free * f / total];
  }

  @override
  void performLayout() {
    assert(childCount == _flexes.length, 'un poids par enfant');
    assert(constraints.hasBoundedWidth, 'EqualHeightRow : largeur non bornée');
    final widths = _widths(constraints.maxWidth);
    var tallest = 0.0;
    var child = firstChild;
    var i = 0;
    while (child != null) {
      child.layout(
        BoxConstraints(minWidth: widths[i], maxWidth: widths[i]),
        parentUsesSize: true,
      );
      tallest = math.max(tallest, child.size.height);
      child = childAfter(child);
      i++;
    }
    tallest = constraints.constrainHeight(tallest);
    var x = 0.0;
    child = firstChild;
    i = 0;
    while (child != null) {
      child.layout(
        BoxConstraints.tight(Size(widths[i], tallest)),
        parentUsesSize: true,
      );
      // Sous une taille imposée, un enfant dont le contenu grandit ne le
      // dirait pas à la rangée : elle resterait à l'ancienne hauteur, et il
      // déborderait. Lire sa ligne de base l'inscrit comme mesuré par elle, et
      // la rangée se recalcule avec lui.
      child.getDistanceToBaseline(TextBaseline.alphabetic, onlyReal: true);
      (child.parentData! as EqualHeightParentData).offset = Offset(x, 0);
      x += widths[i] + _gap;
      child = childAfter(child);
      i++;
    }
    size = constraints.constrain(Size(constraints.maxWidth, tallest));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
