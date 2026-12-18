import 'package:flutter/material.dart';

/// Une boîte arrondie à filet fin, avec un liseré gauche d'une autre
/// couleur. Flutter refuse un rayon sur une bordure bicolore (assertion au
/// `paint()`) : la boîte arrondie porte le filet uniforme et coupe son
/// contenu, le liseré est une bordure gauche seule, sans rayon, dedans.
class FinFeesFiletBox extends StatelessWidget {
  final Color color;
  final Color border;
  final Color filet;
  final double filetWidth;
  final BorderRadius radius;
  final EdgeInsetsGeometry padding;
  final List<BoxShadow> shadow;
  final Widget child;

  const FinFeesFiletBox({
    super.key,
    required this.color,
    required this.border,
    required this.filet,
    required this.filetWidth,
    required this.radius,
    required this.padding,
    this.shadow = const [],
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        borderRadius: radius,
        border: Border.all(color: border),
        boxShadow: shadow,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: filet, width: filetWidth),
          ),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
