import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/stacked_bar_line_geometry.dart';
import 'package:school_app_flutter/core/components/charts/stacked_bar_line_layout.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// Le dessin : grille, barres, aire et courbe, puis les étiquettes.
class StackedBarLinePainter extends CustomPainter {
  final List<StackedBarLineSlot> slots;
  final StackedBarLineLayout layout;
  final StackedBarLineStyle style;
  final int? currentIndex;
  final int? hoveredIndex;
  final Set<int> visibleLabels;
  final String Function(double) format;

  /// Avancement de l'entrée, de 0 à 1 : les barres poussent, la courbe se
  /// trace de gauche à droite.
  final double progress;

  /// Les barres autres que [dimIndex] pâlissent de [dim] (0 à 1) : la tranche
  /// survolée ressort (Tableau de bord v2.1, M5). 0 — le défaut — : aucune.
  final double dim;
  final int? dimIndex;

  StackedBarLinePainter({
    required this.slots,
    required this.layout,
    required this.style,
    required this.currentIndex,
    required this.hoveredIndex,
    required this.visibleLabels,
    required this.format,
    required this.progress,
    this.dim = 0,
    this.dimIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _paintHover(canvas);
    _paintGrid(canvas);
    final points = _linePoints();
    // L'aire passe SOUS les barres : peinte par-dessus, elle les délavait.
    _paintLine(canvas, points, area: true);
    _paintBars(canvas);
    _paintLine(canvas, points, area: false);
    _paintValueLabels(canvas, points);
    _paintBottomLabels(canvas);
    _paintRightLabels(canvas, points);
  }

  void _paintHover(Canvas canvas) {
    final i = hoveredIndex;
    if (i == null) return;
    final rect = Rect.fromCenter(
      center: Offset(layout.centerX(i), layout.plot.center.dy),
      width: layout.pitch,
      height: layout.plot.height,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..color = AppColors.border.withValues(
          alpha: AppDimensions.stackedChartHoverAlpha,
        ),
    );
  }

  void _paintGrid(Canvas canvas) {
    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (final tick in layout.axis.ticks) {
      final y = layout.barY(tick);
      _dashed(canvas, Offset(layout.plot.left, y), layout.plot.right, grid);
      final label = style.paintText(format(tick), style.axisStyle);
      label.paint(
        canvas,
        Offset(
          layout.plot.left - AppDimensions.stackedChartAxisGap - label.width,
          y - label.height / 2,
        ),
      );
    }
  }

  void _dashed(Canvas canvas, Offset from, double toX, Paint paint) {
    const dash = 4.0;
    for (var x = from.dx; x < toX; x += dash * 2) {
      canvas.drawLine(
        Offset(x, from.dy),
        Offset(math.min(x + dash, toX), from.dy),
        paint,
      );
    }
  }

  void _paintBars(Canvas canvas) {
    for (var i = 0; i < slots.length; i++) {
      final colors = i == currentIndex
          ? style.currentSegmentColors
          : style.segmentColors;
      final topSegment = slots[i].segments.lastIndexWhere((v) => v > 0);
      var base = 0.0;
      for (var s = 0; s < slots[i].segments.length; s++) {
        final value = slots[i].segments[s] * progress;
        if (value <= 0) continue;
        final top = layout.barY(base + value);
        final bottom = layout.barY(base);
        final rect = Rect.fromLTRB(
          layout.centerX(i) - layout.barWidth / 2,
          top,
          layout.centerX(i) + layout.barWidth / 2,
          bottom,
        );
        const radius = Radius.circular(
          AppDimensions.enrollmentStatsChartPaceBorderRadius,
        );
        canvas.drawRRect(
          s == topSegment
              ? RRect.fromRectAndCorners(
                  rect,
                  topLeft: radius,
                  topRight: radius,
                )
              : RRect.fromRectAndCorners(rect),
          Paint()
            ..color = i == dimIndex || dim == 0
                ? colors[s % colors.length]
                : colors[s % colors.length].withValues(
                    alpha:
                        colors[s % colors.length].a *
                        (1 - dim * (1 - AppDimensions.chartDimOpacity)),
                  ),
        );
        base += value;
      }
      if (i == currentIndex) {
        canvas.drawRect(
          Rect.fromLTWH(
            layout.centerX(i) - layout.barWidth / 2,
            layout.plot.bottom + 1,
            layout.barWidth,
            AppDimensions.stackedChartAccentHeight,
          ),
          Paint()..color = style.accentColor,
        );
      }
    }
  }

  List<Offset?> _linePoints() => [
    for (var i = 0; i < slots.length; i++)
      slots[i].lineValue == null
          ? null
          : Offset(layout.centerX(i), layout.lineY(slots[i].lineValue!)),
  ];

  /// [area] : l'aire sous la courbe seule ; sinon le trait et ses points.
  void _paintLine(Canvas canvas, List<Offset?> points, {required bool area}) {
    final drawn = points.whereType<Offset>().toList();
    if (drawn.isEmpty) return;
    final reach =
        layout.plot.left +
        (layout.plot.width * progress).clamp(0, layout.plot.width);
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, reach, layout.plot.bottom + 1));

    final line = Path()..moveTo(drawn.first.dx, drawn.first.dy);
    for (final p in drawn.skip(1)) {
      line.lineTo(p.dx, p.dy);
    }
    if (area) {
      final fill = Path.from(line)
        ..lineTo(drawn.last.dx, layout.plot.bottom)
        ..lineTo(drawn.first.dx, layout.plot.bottom)
        ..close();
      canvas.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              style.lineColor.withValues(
                alpha: AppDimensions.stackedChartAreaAlpha,
              ),
              style.lineColor.withValues(alpha: 0),
            ],
          ).createShader(layout.plot),
      );
    } else {
      canvas.drawPath(
        line,
        Paint()
          ..color = style.lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppDimensions.stackedChartLineWidth,
      );
      for (final p in drawn) {
        canvas.drawCircle(
          p,
          AppDimensions.stackedChartPointRadius,
          Paint()..color = AppColors.surfaceRaised,
        );
        canvas.drawCircle(
          p,
          AppDimensions.stackedChartPointRadius,
          Paint()
            ..color = style.lineColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = AppDimensions.stackedChartPointStroke,
        );
      }
    }
    canvas.restore();
  }

  void _paintValueLabels(Canvas canvas, List<Offset?> points) {
    const gap = AppDimensions.stackedChartLabelGap;
    for (var i = 0; i < slots.length; i++) {
      final total = slots[i].total;
      if (total <= 0) continue;
      final current = i == currentIndex;
      final top = layout.barY(total * progress);
      final barHeight = layout.plot.bottom - top;
      final probe = style.paintText(format(total), style.valueStyle);
      final placement = placeValueLabel(
        barTopY: top,
        barHeight: barHeight,
        curveY: points[i]?.dy,
        labelHeight: probe.height,
        gap: gap,
        markerRadius: AppDimensions.stackedChartPointRadius,
      );
      final TextStyle textStyle = switch (placement) {
        ValueLabelPlacement.insideBar => style.valueStyle.copyWith(
          color: AppColors.surfaceRaised,
        ),
        _ when current => style.accentStyle,
        _ => style.valueStyle,
      };
      final label = style.paintText(format(total), textStyle);
      final y = switch (placement) {
        ValueLabelPlacement.aboveBar => top - gap - label.height,
        ValueLabelPlacement.insideBar => top + gap,
        ValueLabelPlacement.aboveCurve =>
          points[i]!.dy -
              AppDimensions.stackedChartPointRadius -
              gap -
              label.height,
      };
      label.paint(canvas, Offset(layout.centerX(i) - label.width / 2, y));
    }
  }

  void _paintBottomLabels(Canvas canvas) {
    for (final i in visibleLabels) {
      final textStyle = i == currentIndex ? style.accentStyle : style.axisStyle;
      final label = style.paintText(slots[i].label, textStyle);
      label.paint(
        canvas,
        Offset(
          layout.centerX(i) - label.width / 2,
          layout.plot.bottom +
              AppDimensions.stackedChartAccentHeight +
              AppDimensions.stackedChartLabelGap,
        ),
      );
    }
  }

  void _paintRightLabels(Canvas canvas, List<Offset?> points) {
    final drawn = [
      for (var i = 0; i < slots.length; i++)
        if (points[i] != null) (slots[i].lineValue!, points[i]!),
    ];
    if (drawn.isEmpty || progress < 1) return;
    final x = layout.plot.right + AppDimensions.stackedChartAxisGap;
    final last = style.paintText(format(drawn.last.$1), style.accentStyle);
    last.paint(canvas, Offset(x, drawn.last.$2.dy - last.height / 2));
    if (drawn.length < 2) return;
    final first = style.paintText(
      format(drawn.first.$1),
      style.axisStyle.copyWith(
        color: style.lineColor.withValues(
          alpha: AppDimensions.stackedChartFirstLineLabelAlpha,
        ),
      ),
    );
    if (!showsFirstLineLabel(
      firstY: drawn.first.$2.dy,
      lastY: drawn.last.$2.dy,
      labelHeight: last.height,
    )) {
      return;
    }
    first.paint(canvas, Offset(x, drawn.first.$2.dy - first.height / 2));
  }

  @override
  bool shouldRepaint(StackedBarLinePainter old) =>
      old.slots != slots ||
      old.progress != progress ||
      old.hoveredIndex != hoveredIndex ||
      old.dim != dim ||
      old.dimIndex != dimIndex ||
      old.currentIndex != currentIndex ||
      old.layout.plot != layout.plot;
}
