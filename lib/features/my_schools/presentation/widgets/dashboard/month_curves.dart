import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/totals_panel.dart';

class MonthCurve {
  final String label;
  final Color color;

  /// Une valeur par mois affiché.
  final List<int> values;

  const MonthCurve(this.label, this.color, this.values);
}

/// Plusieurs courbes sur les mêmes mois. Survoler ou toucher un mois lit ses
/// valeurs, de la plus haute à la plus basse.
class MonthCurves extends StatefulWidget {
  final List<DateTime> months;
  final List<MonthCurve> curves;
  final bool Function(DateTime month) isCurrent;
  final String Function(DateTime month) monthLabel;
  final String Function(int value) valueLabel;

  const MonthCurves({
    super.key,
    required this.months,
    required this.curves,
    required this.isCurrent,
    required this.monthLabel,
    required this.valueLabel,
  });

  @override
  State<MonthCurves> createState() => _MonthCurvesState();
}

class _MonthCurvesState extends State<MonthCurves> {
  static const double _inset = 20;
  static const double _tipWidth = 210;

  int? _month;

  double _x(int index, double width) => widget.months.length == 1
      ? width / 2
      : _inset + (width - 2 * _inset) * index / (widget.months.length - 1);

  void _read(double dx, double width) {
    var nearest = 0;
    for (var i = 1; i < widget.months.length; i++) {
      if ((_x(i, width) - dx).abs() < (_x(nearest, width) - dx).abs()) {
        nearest = i;
      }
    }
    if (nearest != _month) setState(() => _month = nearest);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = width < 480 ? 180.0 : 240.0;
      final month = _month;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: MouseRegion(
                    onExit: (_) => setState(() => _month = null),
                    onHover: (event) => _read(event.localPosition.dx, width),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (d) => _read(d.localPosition.dx, width),
                      child: ExcludeSemantics(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: etDuration(context, AppMotion.dashTrace),
                          curve: AppMotion.outCurve,
                          builder: (context, progress, _) => CustomPaint(
                            painter: _CurvesPainter(
                              curves: widget.curves,
                              dotted: widget.isCurrent(widget.months.last),
                              xs: [
                                for (var i = 0; i < widget.months.length; i++)
                                  _x(i, width),
                              ],
                              progress: progress,
                              selected: month,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (month != null)
                  Positioned(
                    top: 0,
                    left: (_x(month, width) + AppSpacing.md).clamp(
                      0.0,
                      math.max(0.0, width - _tipWidth),
                    ),
                    width: math.min(_tipWidth, width),
                    child: IgnorePointer(child: _tip(month)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.tight),
          _monthsRow(width),
        ],
      );
    },
  );

  /// Chaque mois sous son point ; un lecteur d'écran y lit ses valeurs.
  Widget _monthsRow(double width) => CustomMultiChildLayout(
    delegate: _MonthsLayout([
      for (var i = 0; i < widget.months.length; i++) _x(i, width),
    ], MediaQuery.textScalerOf(context).scale(20)),
    children: [
      for (final (index, month) in widget.months.indexed)
        LayoutId(
          id: index,
          child: Semantics(
            label: [
              widget.monthLabel(month),
              for (final c in widget.curves)
                '${c.label} ${widget.valueLabel(c.values[index])}',
            ].join(', '),
            excludeSemantics: true,
            child: Text(
              widget.monthLabel(month),
              maxLines: 1,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w500,
                color: widget.isCurrent(month)
                    ? AppColors.terreCuiteInk
                    : AppColors.finCollectIdleInk,
              ),
            ),
          ),
        ),
    ],
  );

  Widget _tip(int month) {
    final ranked = [...widget.curves]
      ..sort((a, b) => b.values[month].compareTo(a.values[month]));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
        boxShadow: AppElevation.shadowRaised,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.monthLabel(widget.months[month]),
              style: AppTextStyles.action.copyWith(
                fontSize: 13,
                color: AppColors.bleuProfond,
              ),
            ),
            for (final curve in ranked)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: SeriesKey(
                  color: curve.color,
                  label: curve.label,
                  value: widget.valueLabel(curve.values[month]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Centre chaque libellé sous son point, sans sortir du tracé.
class _MonthsLayout extends MultiChildLayoutDelegate {
  final List<double> xs;
  final double height;

  _MonthsLayout(this.xs, this.height);

  @override
  Size getSize(BoxConstraints constraints) =>
      Size(constraints.maxWidth, height);

  @override
  void performLayout(Size size) {
    for (final (index, x) in xs.indexed) {
      final label = layoutChild(index, BoxConstraints.loose(size));
      positionChild(
        index,
        Offset(
          (x - label.width / 2).clamp(
            0.0,
            math.max(0.0, size.width - label.width),
          ),
          0,
        ),
      );
    }
  }

  @override
  bool shouldRelayout(_MonthsLayout old) =>
      old.height != height ||
      old.xs.length != xs.length ||
      (xs.isNotEmpty && old.xs.last != xs.last);
}

class _CurvesPainter extends CustomPainter {
  final List<MonthCurve> curves;
  final List<double> xs;

  /// Le dernier segment, vers le mois en cours.
  final bool dotted;
  final double progress;
  final int? selected;

  const _CurvesPainter({
    required this.curves,
    required this.xs,
    required this.dotted,
    required this.progress,
    required this.selected,
  });

  static const double _top = 14;
  static const double _bottom = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final highest = curves
        .expand((c) => c.values)
        .fold(0, (a, b) => math.max(a, b));
    final floor = size.height - _bottom;
    double y(int value) => highest == 0
        ? floor
        : floor - (floor - _top) * (value / (highest * 1.12));

    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var i = 1; i <= 4; i++) {
      final at = floor - (floor - _top / 2) * i / 4;
      _dashed(canvas, Offset(0, at), Offset(size.width, at), grid, 4, 5);
    }
    canvas.drawLine(Offset(0, floor), Offset(size.width, floor), grid);

    if (selected case final month?) {
      canvas.drawLine(
        Offset(xs[month], 0),
        Offset(xs[month], floor),
        Paint()
          ..color = AppColors.bleuArdoise.withValues(alpha: 0.3)
          ..strokeWidth = 1,
      );
    }

    // La courbe se découvre de gauche à droite, à l'échelle définitive.
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(0, 0, size.width * progress, size.height));
    for (final curve in curves) {
      final line = Paint()
        ..color = curve.color
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final points = [
        for (final (i, value) in curve.values.indexed) Offset(xs[i], y(value)),
      ];
      for (var i = 1; i < points.length; i++) {
        if (dotted && i == points.length - 1) {
          _dashed(canvas, points[i - 1], points[i], line, 3, 6);
        } else {
          canvas.drawLine(points[i - 1], points[i], line);
        }
      }
      for (final point in points) {
        canvas
          ..drawCircle(point, 4, Paint()..color = AppColors.surfaceRaised)
          ..drawCircle(point, 3.6, line..strokeWidth = 2);
      }
    }
    canvas.restore();
  }

  static void _dashed(
    Canvas canvas,
    Offset from,
    Offset to,
    Paint paint,
    double dash,
    double gap,
  ) {
    final length = (to - from).distance;
    if (length == 0) return;
    final step = (to - from) / length;
    for (var at = 0.0; at < length; at += dash + gap) {
      canvas.drawLine(
        from + step * at,
        from + step * math.min(at + dash, length),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CurvesPainter old) =>
      old.progress != progress ||
      old.selected != selected ||
      old.curves != curves ||
      old.xs.length != xs.length ||
      (xs.isNotEmpty && old.xs.last != xs.last);
}
