import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'class_dash_harness.dart';

/// Les captures à comparer aux maquettes ; sans dossier, rien n'est écrit :
/// `flutter test --dart-define=CAPTURES=/chemin …`.
void main() {
  const wanted = bool.hasEnvironment('CAPTURES');

  for (final (name, size) in const [
    ('1280', Size(1196, 2360)),
    ('1440', Size(1356, 2360)),
    ('800', Size(800, 2500)),
    ('360', Size(360, 3300)),
  ]) {
    testWidgets('capture $name', skip: !wanted, (tester) async {
      await tester.runAsync(loadFonts);
      final bench = ClassDashBench();
      await bench.pump(tester, size: size);
      await bench.shoot(tester, 'page-$name');
      await tester.tap(find.text('Primaire').first);
      await tester.pumpAndSettle();
      await bench.shoot(tester, 'cycle-$name');
    });
  }

  for (final (name, size) in const [
    ('1280', Size(1280, 800)),
    ('360', Size(360, 740)),
  ]) {
    testWidgets('capture fenêtres $name', skip: !wanted, (tester) async {
      await tester.runAsync(loadFonts);
      final bench = ClassDashBench();
      await bench.pump(tester, size: size);
      await tester.tap(find.text('INACTIFS').first);
      await tester.pumpAndSettle();
      await bench.shoot(tester, 'inactifs-$name');
      await tester.ensureVisible(find.text('2ème primaire A').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('2ème primaire A').last);
      await tester.pumpAndSettle();
      await bench.shoot(tester, 'classe-inactifs-$name');
      await tester.tap(find.text('Actifs').last);
      await tester.pumpAndSettle();
      await bench.shoot(tester, 'classe-$name');
    });
  }
}
