import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';

import 'first_enrollment_fixtures.dart';
import 'first_enrollment_harness.dart';

/// §5 : les états de la zone de résultats (A7, A9).
void main() {
  late FirstEnrollmentHarness h;
  setUp(() => h = FirstEnrollmentHarness());
  tearDown(() => h.dispose());

  testWidgets('aucun élève inscrit : l’état vide propose d’inscrire', (
    tester,
  ) async {
    await h.pump(tester, window: const Size(1280, 1400), rows: const []);
    expect(find.text('Aucun élève inscrit pour l’instant'), findsOneWidget);
  });

  testWidgets('aucune correspondance sur un nom : « Inscrire cet élève »', (
    tester,
  ) async {
    await h.pump(
      tester,
      window: const Size(1280, 1400),
      query: const FirstEnrollmentQuery(lastName: 'ZZZ'),
    );
    expect(find.text('Aucun élève ne correspond'), findsOneWidget);
    // Le total reste celui de l'année, pas celui de la recherche (spec §4.6).
    expect(find.text('0 élève sur 478'), findsOneWidget);
    expect(find.text('Inscrire cet élève'), findsOneWidget);
    expect(find.text('Effacer les critères'), findsOneWidget);
  });

  testWidgets('la première page dit « 1–20 sur 478 élèves »', (tester) async {
    await h.pump(tester, window: const Size(1280, 3000));
    expect(find.text('1–20 sur 478 élèves'), findsOneWidget);
    expect(demoRows(), hasLength(478));
  });

  testWidgets('ouvrir une ligne passe la ligne à la page', (tester) async {
    await h.pump(tester, window: const Size(1280, 3000));
    await tester.tap(find.byTooltip('Voir le dossier').first);
    expect(h.opened, hasLength(1));
  });
}
