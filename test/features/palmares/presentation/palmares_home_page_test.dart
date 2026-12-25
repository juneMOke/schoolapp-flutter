import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

import '../../../test_helpers/reference_formats.dart';
import 'palmares_demo.dart';
import 'palmares_home_harness.dart';

void main() {
  late PalmaresHomeHarness h;

  setUp(() => h = PalmaresHomeHarness()..setUp());
  tearDown(() => h.tearDown());

  Future<void> touch(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final format in kReferenceFormats) {
    for (final tab in ['proclamation', 'prix', 'cotes']) {
      testWidgets('onglet $tab sans débordement — $format', (tester) async {
        await h.pump(
          tester,
          query: 'onglet=$tab',
          size: format.size,
          textScale: format.textScale,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Palmarès provisoire'), findsOneWidget);
      });
    }
  }

  testWidgets('sans classe nommée, la première ; l’adresse la dit', (
    tester,
  ) async {
    await h.pump(tester);
    expect(h.repository.asked.single.scope, ResultsScope.classroom);
    expect(h.repository.asked.single.scopeId, roomA);
    expect(h.address, {'classe': roomA, 'cible': cible});
  });

  testWidgets('un lien au niveau ouvre sa première classe, sur son temps', (
    tester,
  ) async {
    await h.pump(tester, query: 'perimetre=niveau&id=$level7&cible=$cible');
    expect(h.repository.asked.single.scopeId, roomA);
    expect(h.repository.asked.single.cibleKey, cible);
    expect(h.address, {'classe': roomA, 'cible': cible});
  });

  testWidgets('une cible inconnue est corrigée par celle du serveur', (
    tester,
  ) async {
    await h.pump(tester, query: 'classe=$roomA&cible=TRIMESTER:PERIODE:9');
    expect(h.address['cible'], cible);
  });

  testWidgets('proclamation : par mention, sous le seuil replié', (
    tester,
  ) async {
    await h.pump(tester);
    expect(h.repository.calls, ['proclamation']);
    for (final mention in ['Grande distinction', 'Distinction', 'Passable']) {
      expect(find.text(mention), findsOneWidget);
    }
    expect(find.text('TSHALA MUKEBA Christian'), findsNothing);
    await touch(tester, find.text('Sous le seuil').last);
    expect(find.text('TSHALA MUKEBA Christian'), findsOneWidget);
  });

  testWidgets('un ex æquo se dit', (tester) async {
    h.repository.proclamationAnswer = demoProclamation(tied: true);
    await h.pump(tester);
    expect(find.textContaining('ex æquo'), findsWidgets);
  });

  testWidgets('l’élève s’ouvre, s’écrit, et passe au suivant au clavier', (
    tester,
  ) async {
    await h.pump(tester);
    await touch(tester, find.text('TSHALA KASONGO Sarah'));
    expect(h.address['eleve'], sarah);
    expect(find.text('303 / 380 points'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(h.address['eleve'], uid(102));
    expect(h.repository.calls.where((c) => c == 'grid'), hasLength(1));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(h.address.containsKey('eleve'), isFalse);
  });

  testWidgets('un lien vers un élève ouvre sa fiche, même sans le temps', (
    tester,
  ) async {
    await h.pump(tester, query: 'classe=$roomA&eleve=$sarah');
    expect(find.text('303 / 380 points'), findsOneWidget);
  });

  testWidgets('les onglets s’écrivent dans l’adresse et chargent une fois', (
    tester,
  ) async {
    await h.pump(tester);
    await touch(tester, find.text('Feuille de cotes'));
    expect(h.address['onglet'], 'cotes');
    await touch(tester, find.text('Proclamation'));
    await touch(tester, find.text('Feuille de cotes'));
    expect(h.repository.calls, ['proclamation', 'grid']);
  });

  testWidgets('la feuille de cotes s’imprime dans l’affichage choisi', (
    tester,
  ) async {
    await h.pump(tester, query: 'onglet=cotes');
    await touch(tester, find.text('Pourcentages'));
    await touch(tester, find.text('Imprimer').last);
    expect(h.repository.calls, contains('gridPdf:POURCENTAGES'));
  });

  testWidgets('les prix changent de périmètre ; les branches au niveau', (
    tester,
  ) async {
    await h.pump(tester, query: 'onglet=prix');
    expect(
      h.repository.calls,
      containsAll(['leaders:LEVEL', 'branches:LEVEL']),
    );
    await touch(tester, find.text('Imprimer').last);
    expect(h.repository.calls, contains('branchesPdf:LEVEL'));
    await touch(tester, find.text('Toute l’école'));
    expect(h.address['prix'], 'ecole');
    expect(h.repository.calls, contains('leaders:SCHOOL'));
    expect(h.repository.calls, isNot(contains('branches:SCHOOL')));
  });

  testWidgets('un prix d’une autre classe s’ouvre, sans mentir à l’adresse', (
    tester,
  ) async {
    await h.pump(tester, query: 'onglet=prix');
    await touch(tester, find.text('MWEPU KABEYA Josué').first);
    expect(h.repository.calls, contains('grid'));
    expect(h.address.containsKey('eleve'), isFalse);
    expect(h.address['classe'], roomA);
  });

  testWidgets('provisoire : la cérémonie ne se lance pas', (tester) async {
    await h.pump(tester);
    await touch(tester, find.text('Lancer la cérémonie'));
    expect(find.text('Commencer'), findsNothing);
  });

  testWidgets('cérémonie : réglages, clavier, Échap', (tester) async {
    h.repository.proclamationAnswer = demoProclamation(provisional: false);
    await h.pump(tester);
    await touch(tester, find.text('Lancer la cérémonie'));
    await touch(tester, find.text('Commencer'));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('TSHALA KASONGO Sarah'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.text('TSHALA KASONGO Sarah'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Lancer la cérémonie'), findsOneWidget);
  });

  testWidgets('aucun élève classé : vide, et rien à proclamer', (tester) async {
    h.repository.proclamationAnswer = demoProclamation(
      empty: true,
      provisional: false,
    );
    await h.pump(tester);
    expect(find.text('Aucun élève classé'), findsOneWidget);
    await touch(tester, find.text('Lancer la cérémonie'));
    expect(find.text('Commencer'), findsNothing);
  });

  testWidgets('hors ligne : le bandeau reste, on réessaie', (tester) async {
    h.repository.proclamationFailure = const NetworkFailure('hors ligne');
    await h.pump(tester);
    expect(find.text('7e B'), findsOneWidget);
    h.repository.proclamationFailure = null;
    await touch(tester, find.text('Réessayer'));
    expect(find.text('Palmarès provisoire'), findsOneWidget);
  });
}
