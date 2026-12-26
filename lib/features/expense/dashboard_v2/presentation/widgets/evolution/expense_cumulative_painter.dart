import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_chart_scale.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_chart_frame.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Deux courbes : l'année précédente en pointillé, puis la nôtre, qui se
/// trace de gauche à droite et porte son total à son dernier point.
class ExpenseCumulativePainter extends CustomPainter {
  final List<int> current;
  final List<int> previous;
  final int columns;
  final ExpenseChartScale scale;
  final Color ink;
  final double progress;
  final String endLabel;
  final TextScaler textScaler;

  const ExpenseCumulativePainter({
    required this.current,
    required this.previous,
    required this.columns,
    required this.scale,
    required this.ink,
    required this.progress,
    required this.endLabel,
    required this.textScaler,
  });

  List<Offset> _points(List<int> values, Size size) => [
    for (final (i, v) in values.indexed)
      Offset(
        size.width / columns * (i + 0.5),
        AppDimensions.depTdbChartHeadroom +
            ExpenseChartFrame.plotHeight * (1 - scale.fraction(v)),
      ),
  ];

  static Path _path(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (columns == 0) return;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final before = _points(previous, size);
    if (before.length > 1) {
      line
        ..color = AppColors.textMuted.withValues(alpha: progress.clamp(0, 1))
        ..strokeWidth = 1.5;
      for (final metric in _path(before).computeMetrics()) {
        for (var d = 0.0; d < metric.length; d += 8) {
          canvas.drawPath(metric.extractPath(d, d + 4), line);
        }
      }
    }
    final points = _points(current, size);
    if (points.isEmpty) return;
    line
      ..color = ink
      ..strokeWidth = AppDimensions.depTdbLine;
    for (final metric in _path(points).computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), line);
    }
    final shown = (points.length * progress).ceil().clamp(0, points.length);
    for (final (i, p) in points.take(shown).indexed) {
      final last = i == points.length - 1;
      final radius = AppDimensions.depTdbDot + (last ? 1 : 0);
      canvas
        ..drawCircle(p, radius, Paint()..color = AppColors.surfaceRaised)
        ..drawCircle(
          p,
          radius,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    }
    if (progress < 1) return;
    final text = TextPainter(
      text: TextSpan(
        text: endLabel,
        style: AppTypography.labelSmall.copyWith(
          color: ink,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout(maxWidth: size.width);
    final last = points.last;
    // À droite du point, sinon à sa gauche ; toujours au-dessus de l'axe.
    final fits = last.dx + AppSpacing.sm + text.width <= size.width;
    final dx = fits
        ? last.dx + AppSpacing.sm
        : (last.dx - AppSpacing.sm - text.width).clamp(0.0, size.width);
    final dy = (last.dy - text.height - AppSpacing.xs).clamp(0.0, size.height);
    text
      ..paint(canvas, Offset(dx, dy))
      ..dispose();
  }

  @override
  bool shouldRepaint(ExpenseCumulativePainter old) =>
      old.progress != progress ||
      old.current != current ||
      old.previous != previous ||
      old.endLabel != endLabel ||
      old.textScaler != textScaler;
}
