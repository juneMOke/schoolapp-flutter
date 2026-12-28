import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// Un filet d'accent qui suit les coins arrondis d'une carte, en haut ou au
/// début : plein au milieu, il s'amincit dans les angles.
class CrescentAccent extends CustomPainter {
  final Color color;
  final BorderRadius radius;
  final bool top;

  const CrescentAccent({
    required this.color,
    required this.radius,
    required this.top,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const width = AppDimensions.calendarCardAccent;
    final card = radius.toRRect(Offset.zero & size);
    final hidden = card.shift(
      top ? const Offset(0, width) : const Offset(width, 0),
    );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRRect(card),
        Path()..addRRect(hidden),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(CrescentAccent old) =>
      old.color != color || old.radius != radius || old.top != top;
}
