import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Le filet d'un jour de période : le bas de la case, coins arrondis compris.
class YearUnderlinePainter extends CustomPainter {
  final Radius radius;

  const YearUnderlinePainter({required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = AppDimensions.calendarYearPeriodUnderline;
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(
          0,
          size.height - AppDimensions.agdYearUnderlineDepth,
          size.width,
          size.height,
        ),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, radius).deflate(stroke / 2),
        Paint()
          ..color = AppColors.bleuArdoise.withValues(
            alpha: AppDimensions.calendarYearPeriodUnderlineOpacity,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(YearUnderlinePainter old) => old.radius != radius;
}
