import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/controls/filter_list_nav.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/lists/first_enrollment_lists.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_cards.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_table.dart';

import 'first_enrollment_harness.dart';

/// Règle 13 : l'écran tient aux formats de référence, mesurés sur la largeur
/// reçue par la page (§4.1), texte ×1,3 compris (A12, A13).
void main() {
  late FirstEnrollmentHarness h;
  setUp(() => h = FirstEnrollmentHarness());
  tearDown(() => h.dispose());

  final formats = <String, (Size, double)>{
    '360 téléphone': (const Size(360, 740), 328),
    '740×360 paysage': (const Size(740, 360), 708),
    '600 7″ portrait': (const Size(600, 960), 552),
    '800 10″ portrait': (const Size(800, 1280), 668),
    '960 7″ paysage': (const Size(960, 600), 828),
    '1280 10″ paysage': (const Size(1280, 800), 1148),
    '1440 poste': (const Size(1440, 900), 1112),
    '1920 poste': (const Size(1920, 1080), 1592),
  };

  for (final e in formats.entries) {
    testWidgets('${e.key} : rien ne déborde', (tester) async {
      final (window, received) = e.value;
      await h.pump(tester, window: window, received: received);
      expect(tester.takeException(), isNull);
      // A12 : cartes sous 600, colonne Listes dès 976.
      expect(
        find.byType(FirstEnrollmentCards),
        received < 600 ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(FirstEnrollmentTable),
        received >= 600 ? findsOneWidget : findsNothing,
      );
      expect(find.byType(FilterListNav<dynamic, dynamic>), findsNothing);
      expect(
        // La carte collante garde une copie invisible à sa place : on compte
        // celle qu'on touche.
        find.byType(FirstEnrollmentListsNav).hitTestable(),
        received >= 976 ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(FirstEnrollmentListSelect),
        received >= 976 ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('360 à ×1,3 : rien ne déborde (A13)', (tester) async {
    await h.pump(
      tester,
      window: const Size(360, 740),
      received: 328,
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('1440 à ×1,3 : rien ne déborde', (tester) async {
    await h.pump(
      tester,
      window: const Size(1440, 900),
      received: 1112,
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });
}
