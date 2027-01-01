import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/charts/mirror_bar.dart';
import 'package:school_app_flutter/core/components/charts/stacked_bar_line_chart.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';

/// La semaine de la maquette : du lundi 31 au samedi 5, 57 inscriptions,
/// effectif de 411 au départ.
const _week = [
  StackedBarLineSlot(label: 'lun 31', segments: [11, 0], lineValue: 422),
  StackedBarLineSlot(label: 'mar 1', segments: [4, 0], lineValue: 426),
  StackedBarLineSlot(label: 'mer 2', segments: [6, 0], lineValue: 432),
  StackedBarLineSlot(label: 'jeu 3', segments: [8, 0], lineValue: 440),
  StackedBarLineSlot(label: 'ven 4', segments: [15, 0], lineValue: 455),
  StackedBarLineSlot(label: 'sam 5', segments: [13, 0], lineValue: 468),
];

/// Pose [child] dans une fenêtre de [width] dp : la surface de test fait
/// 800 dp par défaut, et un enfant plus large y serait rogné sans le dire.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 800,
  double textScale = 1,
}) async {
  await tester.binding.setSurfaceSize(Size(width, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 900),
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

StackedBarLineChart _chart({List<String> Function(int)? tooltip}) =>
    StackedBarLineChart(
      slots: _week,
      segmentColors: const [AppColors.bleuArdoise, AppColors.vertSavane],
      currentSegmentColors: const [AppColors.bleuProfond, AppColors.vertSavane],
      currentIndex: 5,
      tooltipLines: tooltip,
      semanticsLabel: '57 inscriptions cette semaine',
    );

void main() {
  group('StackedBarLineChart', () {
    for (final (width, scale) in [(328.0, 1.3), (552.0, 1.0), (1100.0, 1.0)]) {
      testWidgets('se rend sans débordement à $width dp, texte ×$scale', (
        tester,
      ) async {
        await _pump(tester, _chart(), width: width, textScale: scale);
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(StackedBarLineChart)).width, width);
      });
    }

    testWidgets('se lit au lecteur d’écran par son résumé', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _chart());
      expect(
        find.bySemanticsLabel('57 inscriptions cette semaine'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('au survol, la bulle de la tranche ; elle part avec le '
        'pointeur', (tester) async {
      await _pump(
        tester,
        _chart(tooltip: (i) => [_week[i].label, 'Nouveaux élèves : 15']),
      );

      final box = tester.getRect(find.byType(StackedBarLineChart));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset(box.right - 1, box.bottom + 50));
      // La 5e tranche (vendredi), aux trois quarts du tracé.
      await mouse.moveTo(Offset(box.left + box.width * 0.70, box.center.dy));
      await tester.pumpAndSettle();
      expect(find.text('Nouveaux élèves : 15'), findsOneWidget);

      await mouse.moveTo(Offset(box.right - 1, box.bottom + 50));
      await tester.pumpAndSettle();
      expect(find.text('Nouveaux élèves : 15'), findsNothing);
    });

    testWidgets('une période vide se dessine sans lever', (tester) async {
      await _pump(
        tester,
        const StackedBarLineChart(
          slots: [
            StackedBarLineSlot(label: '7h', segments: [0, 0]),
            StackedBarLineSlot(label: '8h', segments: [0, 0]),
          ],
          segmentColors: [AppColors.bleuArdoise, AppColors.vertSavane],
          semanticsLabel: 'Aucune inscription',
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('MirrorBar', () {
    Widget bar(int left, int right, {bool compact = false}) => MirrorBar(
      left: left,
      right: right,
      scaleMax: 107,
      leftColor: AppColors.enrollmentStatsFemale,
      rightColor: AppColors.bleuArdoise,
      compact: compact,
      semanticsLabel: '$left filles, $right garçons',
    );

    testWidgets('l’axe reste au milieu, quels que soient les nombres', (
      tester,
    ) async {
      await _pump(
        tester,
        Column(children: [bar(35, 49), bar(107, 103), bar(0, 7)]),
        width: 400,
      );
      const axis = 200.0;
      // Les filles finissent avant l'axe, les garçons commencent après.
      for (final girls in ['35', '107', '0']) {
        expect(tester.getTopRight(find.text(girls)).dx, lessThan(axis));
      }
      for (final boys in ['49', '103', '7']) {
        expect(tester.getTopLeft(find.text(boys)).dx, greaterThan(axis));
      }
      // Plus d'élèves, barre plus longue : 107 part plus loin de l'axe que 35.
      expect(
        tester.getTopRight(find.text('107')).dx,
        lessThan(tester.getTopRight(find.text('35')).dx),
      );
    });

    testWidgets('variante compacte, texte ×1,3, sans débordement', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        Row(children: [bar(107, 103, compact: true)]),
        width: 160,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('107 filles, 103 garçons'), findsOneWidget);
      handle.dispose();
    });
  });
}
