import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/components/charts/stacked_bar_line_geometry.dart';

/// Une tranche du graphique : une barre empilée et, le cas échéant, un point
/// de la courbe.
class StackedBarLineSlot {
  /// Libellé d'abscisse (« lun 31 », « 10h »).
  final String label;

  /// Les parts de la barre, de bas en haut, dans l'ordre des couleurs.
  final List<double> segments;

  /// Le point de la courbe en fin de tranche, ou `null` pour n'en pas mettre.
  final double? lineValue;

  const StackedBarLineSlot({
    required this.label,
    required this.segments,
    this.lineValue,
  });

  double get total => segments.fold(0, (a, b) => a + b);
}

/// Ce que le peintre et la zone de survol partagent : le cadre du tracé,
/// mesuré une fois pour la taille reçue.
class StackedBarLineLayout {
  final Rect plot;
  final double pitch;
  final double barWidth;
  final NiceAxis axis;
  final double lineMax;

  const StackedBarLineLayout({
    required this.plot,
    required this.pitch,
    required this.barWidth,
    required this.axis,
    required this.lineMax,
  });

  double centerX(int i) => plot.left + pitch * (i + 0.5);

  /// Ordonnée d'une valeur de barre, à l'échelle de gauche.
  double barY(double value) => plot.bottom - value / axis.max * plot.height;

  /// Ordonnée d'une valeur de courbe, à l'échelle de droite : de zéro, au
  /// pied du tracé, à la plus grande valeur, sur sa ligne du haut. Une échelle
  /// partant de zéro montre l'effectif tel qu'il est — une courbe presque
  /// plate quand quelques inscriptions s'ajoutent à quatre cents.
  double lineY(double value) =>
      lineMax <= 0 ? plot.bottom : plot.bottom - value / lineMax * plot.height;
}

/// Styles et couleurs du dessin, résolus par le widget.
class StackedBarLineStyle {
  final List<Color> segmentColors;
  final List<Color> currentSegmentColors;
  final Color lineColor;
  final Color accentColor;
  final TextStyle axisStyle;
  final TextStyle valueStyle;
  final TextStyle accentStyle;
  final TextScaler textScaler;
  final TextDirection textDirection;

  const StackedBarLineStyle({
    required this.segmentColors,
    required this.currentSegmentColors,
    required this.lineColor,
    required this.accentColor,
    required this.axisStyle,
    required this.valueStyle,
    required this.accentStyle,
    required this.textScaler,
    required this.textDirection,
  });

  /// L'écart entre deux centres de libellés d'abscisse : le plus large des
  /// [labels] (en relief, donc en gras), plus une marge de part et d'autre,
  /// jamais sous le plancher du socle.
  double axisLabelSpacing(List<String> labels) {
    final widest = labels.fold<double>(
      0,
      (m, l) => math.max(m, paintText(l, accentStyle).width),
    );
    return math.max(
      AppDimensions.chartAxisLabelMinSpacing,
      widest + AppDimensions.stackedChartAxisGap * 2,
    );
  }

  TextPainter paintText(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: textDirection,
    textScaler: textScaler,
    maxLines: 1,
  )..layout();
}
