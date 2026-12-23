import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// La courbe P1 à P6 d'un élève, avec la ligne des 50 % (C16). Une étape
/// sans note coupe la courbe. Elle se trace à l'arrivée, sauf si
/// l'appareil réduit les animations.
class ClassResultsSparkline extends StatelessWidget {
  final List<double?> values;
  final int seuil;

  /// Change à chaque réponse : la courbe se retrace.
  final Object? replayKey;
  final double width;

  const ClassResultsSparkline({
    super.key,
    required this.values,
    required this.seuil,
    this.replayKey,
    this.width = AppDimensions.rclSparkWidth,
  });

  @override
  Widget build(BuildContext context) {
    final size = Size(width, AppDimensions.rclSparkHeight);
    if (!resultsMotion(context)) {
      return CustomPaint(size: size, painter: _Painter(values, seuil, 1));
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey(replayKey),
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.shine,
      curve: AppMotion.outCurve,
      builder: (context, t, _) =>
          CustomPaint(size: size, painter: _Painter(values, seuil, t)),
    );
  }
}

class _Painter extends CustomPainter {
  final List<double?> values;
  final int seuil;
  final double progress;

  _Painter(this.values, this.seuil, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    double y(double v) => size.height * (1 - v.clamp(0, 100) / 100);
    final half = Paint()
      ..color = AppColors.rtbLineSoft
      ..strokeWidth = AppDimensions.rtbDivider;
    for (var x = 0.0; x < size.width; x += AppDimensions.rtbDash * 2) {
      canvas.drawLine(
        Offset(x, y(seuil.toDouble())),
        Offset(x + AppDimensions.rtbDash, y(seuil.toDouble())),
        half,
      );
    }
    // Les étapes à venir ne laissent pas de vide à droite.
    final count = values.lastIndexWhere((v) => v != null) + 1;
    final step = count <= 1 ? 0.0 : size.width / (count - 1);
    final shown = (count * progress).ceil();
    final line = Paint()
      ..color = AppColors.vertSavane
      ..strokeWidth = AppDimensions.rtbChartLineParent
      ..style = PaintingStyle.stroke;
    final hole = Paint()..color = AppColors.surfaceRaised;
    final points = <Offset>[];
    Offset? previous;
    for (var i = 0; i < shown; i++) {
      final v = values[i];
      if (v == null) {
        previous = null;
        continue;
      }
      final point = Offset(count == 1 ? size.width / 2 : i * step, y(v));
      if (previous != null) canvas.drawLine(previous, point, line);
      points.add(point);
      previous = point;
    }
    // Des points creux, par-dessus le trait.
    for (final point in points) {
      canvas
        ..drawCircle(point, AppDimensions.rclSparkDot, hole)
        ..drawCircle(point, AppDimensions.rclSparkDot, line);
    }
  }

  @override
  bool shouldRepaint(_Painter old) =>
      old.progress != progress || old.values != values || old.seuil != seuil;
}
