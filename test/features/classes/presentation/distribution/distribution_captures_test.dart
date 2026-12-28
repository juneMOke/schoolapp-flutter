@Tags(['captures'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'distribution_fixtures.dart';
import 'distribution_harness.dart';

/// Les images comparées à la maquette ; sans `--dart-define=CAPTURES=…`, rien
/// à faire.
void main() {
  if (const String.fromEnvironment('CAPTURES').isEmpty) {
    test('captures désactivées', () {});
    return;
  }
  setUpAll(loadFonts);

  for (final (name, size) in const [
    ('360', Size(360, 1500)),
    ('800', Size(716, 1280)),
    ('1280', Size(1196, 950)),
    ('1440', Size(1160, 950)),
  ]) {
    testWidgets('accueil $name', (tester) async {
      final bench = DistributionBench(board: mockupBoard);
      await bench.pump(tester, size: size);
      await bench.shoot(tester, 'accueil-$name');
    });
    for (final id in ['m3', 'p1', 'p3', 'h1', 'p2']) {
      testWidgets('niveau $id $name', (tester) async {
        final bench = DistributionBench(board: mockupBoard);
        await bench.pump(tester, size: size, location: '/org?level=$id');
        await bench.shoot(tester, 'niveau-$id-$name');
      });
    }
  }

  testWidgets('aperçu, transfert, rééquilibrage', (tester) async {
    final bench = DistributionBench(board: mockupBoard);
    await bench.pump(
      tester,
      size: const Size(1196, 950),
      location: '/org?level=m3',
    );
    await tester.ensureVisible(find.text("Voir l'aperçu de la répartition"));
    await tester.tap(find.text("Voir l'aperçu de la répartition"));
    await settle(tester);
    await bench.shoot(tester, 'apercu');
    await tester.tap(find.text('Appliquer la répartition'));
    await settle(tester);
    await bench.shoot(tester, 'applique');
  });

  testWidgets('fenêtres', (tester) async {
    final bench = DistributionBench(board: mockupBoard);
    await bench.pump(
      tester,
      size: const Size(1196, 950),
      location: '/org?level=h1',
    );
    await tester.tap(find.text('Rééquilibrer').hitTestable());
    await settle(tester);
    await bench.shoot(tester, 'reequilibrer');
    await tester.tap(find.text('Annuler'));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.swap_horiz_rounded).hitTestable().first);
    await settle(tester);
    await bench.shoot(tester, 'transferer');
  });
}
