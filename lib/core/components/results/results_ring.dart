import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un anneau : rail, puis l'arc de la part faite, depuis midi.
class ResultsRingPainter extends CustomPainter {
  final double fraction;
  final Color color;
  final double stroke;
  final Color track;

  ResultsRingPainter({
    required this.fraction,
    required this.color,
    this.stroke = AppDimensions.rtbRingStroke,
    this.track = AppColors.rtbTrack,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final rail = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(arc, 0, 2 * math.pi, false, rail);
    if (fraction <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      arc,
      -math.pi / 2,
      2 * math.pi * fraction.clamp(0.0, 1.0),
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(ResultsRingPainter old) =>
      old.fraction != fraction ||
      old.color != color ||
      old.track != track ||
      old.stroke != stroke;
}

/// Un anneau qui se trace jusqu'à sa part, puis glisse vers la suivante ;
/// plein, il passe au vert et émet un halo ([ResultsHalo]).
class ResultsRing extends StatelessWidget {
  /// De 0 à 1.
  final double fraction;
  final double size;
  final double stroke;
  final Color color;
  final Color completeColor;

  /// Le rail ; celui du papier par défaut.
  final Color track;

  /// Change pour retracer l'anneau depuis zéro (un autre cours).
  final Object? replayKey;

  const ResultsRing({
    super.key,
    required this.fraction,
    this.size = AppDimensions.rtbRingSmall,
    this.stroke = AppDimensions.rtbRingSmallStroke,
    this.color = AppColors.warning,
    this.completeColor = AppColors.vertSavane,
    this.track = AppColors.rtbTrack,
    this.replayKey,
  });

  @override
  Widget build(BuildContext context) {
    final complete = fraction >= 1;
    final motion =
        resultsMotion(context) && DashboardMotion.of(context).figuresMove;
    final target = complete ? completeColor : color;
    Widget paint(double f, Color c) => SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: ResultsRingPainter(
          fraction: f,
          color: c,
          stroke: stroke,
          track: track,
        ),
      ),
    );
    final ring = motion
        ? TweenAnimationBuilder<double>(
            key: ValueKey(replayKey),
            tween: Tween(begin: 0, end: fraction),
            duration: DashboardMotion.of(context).ring,
            curve: AppMotion.outCurve,
            builder: (context, f, _) => TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: target),
              duration: AppMotion.standard,
              builder: (context, c, _) => paint(f, c ?? target),
            ),
          )
        : paint(fraction, target);
    return ResultsHalo(active: complete, color: completeColor, child: ring);
  }
}
