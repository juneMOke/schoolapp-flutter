import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/charts/stacked_bar_line_geometry.dart';

void main() {
  group('NiceAxis — graduations rondes', () {
    test('15 inscriptions : 0 / 5 / 10 / 15, pas 0 / 8 / 15', () {
      final axis = NiceAxis.forMax(15);
      expect(axis.ticks, [0, 5, 10, 15]);
    });

    test('4 inscriptions : 0 / 2 / 4', () {
      expect(NiceAxis.forMax(4).ticks, [0, 2, 4]);
    });

    test('la borne haute couvre toujours la plus grande valeur', () {
      for (final max in [1, 3, 7, 13, 57, 61, 468, 1499]) {
        final axis = NiceAxis.forMax(max.toDouble());
        expect(axis.max, greaterThanOrEqualTo(max), reason: '$max');
        expect(axis.max % axis.step, 0, reason: '$max');
      }
    });

    test('jamais un pas de moitié d’élève', () {
      expect(NiceAxis.forMax(1).step, 1);
      expect(NiceAxis.forMax(2).step, 1);
    });

    test('une série vide garde une grille', () {
      expect(NiceAxis.forMax(0).ticks, [0, 1]);
    });
  });

  group('placeValueLabel — le nombre s’écarte de la courbe', () {
    test('sans courbe, au-dessus de la barre', () {
      expect(
        placeValueLabel(
          barTopY: 100,
          barHeight: 80,
          curveY: null,
          labelHeight: 14,
          gap: 4,
          markerRadius: 3.5,
        ),
        ValueLabelPlacement.aboveBar,
      );
    });

    test('la courbe loin au-dessus : au-dessus de la barre', () {
      expect(
        placeValueLabel(
          barTopY: 100,
          barHeight: 80,
          curveY: 40,
          labelHeight: 14,
          gap: 4,
          markerRadius: 3.5,
        ),
        ValueLabelPlacement.aboveBar,
      );
    });

    test('la courbe sur le nombre, barre haute : dans la barre', () {
      expect(
        placeValueLabel(
          barTopY: 100,
          barHeight: 80,
          curveY: 90,
          labelHeight: 14,
          gap: 4,
          markerRadius: 3.5,
        ),
        ValueLabelPlacement.insideBar,
      );
    });

    test('la courbe sur le nombre, barre basse : au-dessus du point', () {
      expect(
        placeValueLabel(
          barTopY: 100,
          barHeight: 10,
          curveY: 92,
          labelHeight: 14,
          gap: 4,
          markerRadius: 3.5,
        ),
        ValueLabelPlacement.aboveCurve,
      );
    });
  });

  group('visibleBottomLabels', () {
    test('une sur deux, et la tranche en cours toujours', () {
      final visible = visibleBottomLabels(
        count: 6,
        step: 2,
        current: 5,
        pitch: 50,
        minSpacing: 44,
      );
      expect(visible, {0, 2, 4, 5});
    });

    test('un voisin trop proche s’efface devant la tranche en cours', () {
      final visible = visibleBottomLabels(
        count: 10,
        step: 2,
        current: 5,
        pitch: 30,
        minSpacing: 44,
      );
      expect(visible.contains(5), isTrue);
      expect(visible.contains(4), isFalse);
      expect(visible.contains(6), isFalse);
    });
  });

  test('le premier libellé de droite se tait s’il chevauche le dernier', () {
    expect(
      showsFirstLineLabel(firstY: 22, lastY: 18, labelHeight: 14),
      isFalse,
    );
    expect(showsFirstLineLabel(firstY: 60, lastY: 18, labelHeight: 14), isTrue);
  });

  test('slotAt : la tranche sous le pointeur, rien hors du tracé', () {
    expect(slotAt(10, plotLeft: 20, pitch: 50, count: 6), isNull);
    expect(slotAt(20, plotLeft: 20, pitch: 50, count: 6), 0);
    expect(slotAt(319, plotLeft: 20, pitch: 50, count: 6), 5);
    expect(slotAt(321, plotLeft: 20, pitch: 50, count: 6), isNull);
  });
}
