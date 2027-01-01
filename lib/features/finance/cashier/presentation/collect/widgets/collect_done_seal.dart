import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Le sceau vert dentelé de « Paiement encaissé » : il rebondit en arrivant.
class CollectDoneSeal extends StatelessWidget {
  const CollectDoneSeal({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: EtBump(
      trigger: null,
      from: AppDimensions.finCollectCheckFrom,
      peak: AppDimensions.finCollectCheckPeak,
      duration: AppMotion.emphasis,
      playOnFirstBuild: true,
      child: CustomPaint(
        size: Size.square(AppDimensions.finCollectDoneSeal),
        painter: _SealPainter(),
      ),
    ),
  );
}

class _SealPainter extends CustomPainter {
  const _SealPainter();

  static const _teeth = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final path = Path();
    for (var i = 0; i < _teeth * 2; i++) {
      final a = math.pi * i / _teeth - math.pi / 2;
      final d = i.isEven ? r : r * 0.86;
      final p = c + Offset(math.cos(a), math.sin(a)) * d;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    final fill = Paint()..color = AppColors.gestureOk;
    canvas
      ..drawPath(path, fill)
      // Les pointes s'arrondissent.
      ..drawPath(
        path,
        Paint()
          ..color = AppColors.gestureOk
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = r * 0.12,
      )
      ..drawPath(
        Path()
          ..moveTo(c.dx - r * 0.36, c.dy + r * 0.02)
          ..lineTo(c.dx - r * 0.1, c.dy + r * 0.28)
          ..lineTo(c.dx + r * 0.38, c.dy - r * 0.26),
        Paint()
          ..color = AppColors.textOnDark
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = r * 0.17,
      );
  }

  @override
  bool shouldRepaint(_SealPainter old) => false;
}
