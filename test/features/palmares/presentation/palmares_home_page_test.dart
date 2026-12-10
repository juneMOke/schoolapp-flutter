import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/ceremony/palmares_ceremony_motion.dart';

import '../../../test_helpers/reference_formats.dart';
import 'palmares_home_harness.dart';

void main() {
  late PalmaresHomeHarness h;

  setUp(() => h = PalmaresHomeHarness()..setUp());
  tearDown(() => h.tearDown());

  for (final format in kReferenceFormats) {
    for (final tab in ['classe', 'grille', 'meilleurs', 'branches']) {
      testWidgets('onglet $tab sans débordement — $format', (tester) async {
        await h.pump(
          tester,
          query: 'onglet=$tab',
          size: format.size,
          textScale: format.textScale,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Palmarès provisoire'), findsWidgets);
      });
    }
  }

  testWidgets('Par classe : groupes de mention, ex æquo, non classés', (
    tester,
  ) async {
    await h.pump(tester);
    expect(h.repository.calls, ['proclamation']);
    expect(find.text('Distinction'), findsWidgets);
    expect(find.text('à partir de 70 %'), findsOneWidget);
    expect(find.text('2e ex æquo'), findsOneWidget);
    expect(find.textContaining('Non classés (aucune note) : '), findsOneWidget);
  });

  testWidgets('les onglets s’écrivent dans l’adresse et chargent une fois', (
    tester,
  ) async {
    await h.pump(tester);
    await tester.tap(find.text('Grille des notes'));
    await tester.pumpAndSettle();
    expect(h.address['onglet'], 'grille');
    expect(h.repository.calls, ['proclamation', 'grid']);
    await tester.tap(find.text('Par classe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grille des notes'));
    await tester.pumpAndSettle();
    expect(h.repository.calls.where((c) => c == 'grid'), hasLength(1));
  });

  testWidgets('la grille s’imprime dans l’affichage choisi', (tester) async {
    await h.pump(tester, query: 'onglet=grille');
    await tester.tap(find.text('Pourcentages').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Imprimer'));
    await tester.pumpAndSettle();
    expect(h.repository.calls, contains('gridPdf:POURCENTAGES'));
  });

  testWidgets('cérémonie : réglages, clavier, Échap', (tester) async {
    await h.pump(tester);
    await tester.tap(find.text('Cérémonie').first);
    await tester.pumpAndSettle();
    expect(find.text('Commencer'), findsOneWidget);
    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    expect(find.text('PROCLAMATION'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Distinction'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    // La 1re place luit en boucle (spec §4.10) : l'écran ne se « pose »
    // jamais, on laisse passer l'arrivée de ses éléments.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('TSHALA KASONGO Sarah'), findsOneWidget);
    // Toute la classe classée est citée par défaut : 3 élèves.
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Commencer'), findsNothing);
    expect(find.text('Par classe'), findsOneWidget);
  });

  testWidgets('réduire les animations : la cérémonie ne luit pas, '
      'l’écran se pose', (tester) async {
    await h.pump(tester, reduceMotion: true);
    await tester.tap(find.text('Cérémonie').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    // Sans animation, rien ne boucle : l'écran se pose.
    await tester.pumpAndSettle();
    expect(find.text('TSHALA KASONGO Sarah'), findsOneWidget);
    expect(find.byType(PalmaresCeremonyGlow), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
