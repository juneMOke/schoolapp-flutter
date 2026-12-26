import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// Le bord gauche épais d'une carte, qui suit l'arrondi et s'affine en haut
/// et en bas : la forme de la carte, moins la même glissée de 3.
class ExpenseCardEdge extends CustomPainter {
  final Color color;
  final BorderRadius radius;

  const ExpenseCardEdge({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final card = radius.toRRect(Offset.zero & size);
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRRect(card),
        Path()
          ..addRRect(card.shift(const Offset(AppDimensions.depSheetEdge, 0))),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(ExpenseCardEdge old) =>
      old.color != color || old.radius != radius;
}
