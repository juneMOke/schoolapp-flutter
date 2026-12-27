import 'package:flutter/painting.dart';

/// Où écrire « Ouverture 5 369 » le long de sa ligne pointillée : dans le
/// cadre, et là où la courbe passe le plus loin.
///
/// [points] : (tranche, hauteur en part du cadre, 0 en bas, 1 en haut) ;
/// [opening] : la ligne, dans la même mesure ; [plot] : le cadre du tracé.
Alignment openingLabelSide({
  required List<(int, double)> points,
  required double opening,
  required int slots,
  required Size plot,
}) {
  // Le libellé, sa marge comprise, dans les mesures du cadre.
  const labelWidth = 96.0;
  const labelHeight = 18.0;
  const clear = 12.0;
  if (points.isEmpty || plot.isEmpty) return Alignment.topRight;

  double x(int slot) => plot.width * (slot + 0.5) / slots;
  final line = opening * plot.height;

  /// La plus petite distance entre la courbe et le milieu du libellé.
  double clearance(Alignment side) {
    final (from, to) = side.x > 0
        ? (plot.width - labelWidth, plot.width)
        : (0.0, labelWidth);
    final middle = line + (side.y < 0 ? 1 : -1) * labelHeight / 2;
    var nearest = double.infinity;
    void see(double at, double height) {
      if (at < from || at > to) return;
      final distance = (height * plot.height - middle).abs();
      if (distance < nearest) nearest = distance;
    }

    for (final (i, (slot, height)) in points.indexed) {
      see(x(slot), height);
      if (i == 0) continue;
      final (previous, start) = points[i - 1];
      for (var step = 1; step < 8; step++) {
        final t = step / 8;
        see(
          x(previous) + (x(slot) - x(previous)) * t,
          start + (height - start) * t,
        );
      }
    }
    return nearest;
  }

  final sides = [
    for (final side in const [
      Alignment.topRight,
      Alignment.bottomRight,
      Alignment.topLeft,
      Alignment.bottomLeft,
    ])
      if (side.y < 0 ? plot.height - line >= labelHeight : line >= labelHeight)
        side,
  ];
  if (sides.isEmpty) return Alignment.topRight;
  var best = sides.first;
  for (final side in sides) {
    final distance = clearance(side);
    if (distance >= clear) return side;
    if (distance > clearance(best)) best = side;
  }
  return best;
}
