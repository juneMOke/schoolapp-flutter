import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/opening_label_side.dart';

void main() {
  const plot = Size(400, 148);

  Alignment side(List<double> heights, double opening, {int slots = 6}) =>
      openingLabelSide(
        points: [for (final (i, h) in heights.indexed) (i, h)],
        opening: opening,
        slots: slots,
        plot: plot,
      );

  test('au-dessus de la ligne, à droite, quand la place est libre', () {
    expect(side([0.8, 0.6, 0.5, 0.4], 0.5), Alignment.topRight);
  });

  test('sous la ligne quand elle touche le haut du cadre', () {
    expect(side([0.6, 0.3, 0.25, 0.12], 0.89), Alignment.bottomRight);
  });

  test('jamais sous la ligne quand elle touche le bas du cadre', () {
    expect(side([0.2, 0.5, 0.6, 0.7], 0.1).y, -1);
  });

  test('la courbe passe à droite : le libellé va à gauche', () {
    expect(
      side([0.9, 0.9, 0.9, 0.6, 0.56, 0.45, 0.5], 0.5, slots: 7),
      Alignment.topLeft,
    );
  });

  test('sans point, la place habituelle', () {
    expect(side([], 0.5), Alignment.topRight);
  });
}
