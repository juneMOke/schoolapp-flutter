import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// L'anneau d'avancement du bandeau, du vert à l'or. Sans agent, il ne dit
/// rien : « 0 % · tout le monde est pointé » se contredirait.
class RegisterProgressRing extends StatelessWidget {
  final int marked;
  final int total;

  const RegisterProgressRing({
    super.key,
    required this.marked,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : marked / total;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: AppDimensions.hrPresRegRing,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: ratio),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.layout,
          curve: AppMotion.glide,
          builder: (context, value, _) => CustomPaint(
            painter: _RingPainter(value),
            child: Center(
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1,
                child: Text(
                  total == 0 ? '—' : '${(value * 100).round()}%',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.kubaBannerOn,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;

  const _RingPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = AppDimensions.hrPresRegRingStroke;
    final box = (Offset.zero & size).deflate(stroke / 2);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      box,
      0,
      2 * math.pi,
      false,
      pen..color = AppColors.kubaBannerOnFaint,
    );
    if (value <= 0) return;
    canvas.drawArc(
      box,
      -math.pi / 2,
      2 * math.pi * value,
      false,
      // Opaque : la teinte du pinceau module celle du dégradé.
      pen
        ..color = AppColors.kubaBannerOn
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.finDashTileCdf, AppColors.orDoux],
        ).createShader(box),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}
