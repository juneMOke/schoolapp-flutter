import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';

import '../account/cashier_account_harness.dart';
import 'cashier_collect_harness.dart';

/// Un texte, espaces insécables ramenés à des espaces ordinaires.
Finder spaced(String text, {bool contains = false}) =>
    find.byWidgetPredicate((w) {
      final data = w is Text ? (w.data ?? w.textSpan?.toPlainText()) : null;
      if (data == null) return false;
      final plain = data.replaceAll('\u00A0', ' ');
      return contains ? plain.contains(text) : plain == text;
    });

Finder get collectButton => find.byIcon(Icons.check_circle_outline);

void main() {
  const wide = Size(1280, 1600);
  const phone = Size(360, 3600);

  testWidgets('maquette 16 : retards cochés, 120 \$ à recevoir', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide);
    expect(find.text('Encaisser un paiement · espèces'), findsOneWidget);
    expect(
      spaced('taux du jour 1 \$ = 2 850 FC', contains: true),
      findsOneWidget,
    );
    expect(find.text('À régler maintenant'), findsNothing);
    expect(find.textContaining('À régler maintenant'), findsOneWidget);
    expect(find.text('Tout décocher'), findsOneWidget);
    // La scolarité (80 \$ échus sur 240 \$) et les fournitures, soldées.
    expect(find.text('réglé en entier'), findsOneWidget);
    expect(spaced('sur 240 \$'), findsOneWidget);
    expect(spaced('120 \$'), findsWidgets);
    expect(collectButton, findsOneWidget);
  });

  testWidgets('maquette 18 : rien de coché, « Encaisser » retenu', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide, preset: const CollectNothing());
    expect(find.text('Cochez au moins un frais'), findsOneWidget);
    await t.tap(
      find.text('Tout décocher').evaluate().isEmpty
          ? find.text('Tout cocher').first
          : find.text('Tout décocher'),
    );
    await t.pumpAndSettle();
    expect(find.text('Cochez au moins un frais'), findsNothing);
  });

  testWidgets('maquette 17 : la scolarité en francs, 228 000 FC', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide);
    await t.tap(find.textContaining('FC · Francs').first);
    await t.pumpAndSettle();
    expect(find.text('Le parent donne en francs'), findsOneWidget);
    expect(
      spaced('80 \$ × 2 850 = 228 000 FC', contains: true),
      findsOneWidget,
    );
    expect(spaced('228 000 FC'), findsWidgets);
    expect(spaced('40 \$'), findsWidgets);
  });

  testWidgets('maquette 20 : vérifier, encaisser, une seule écriture', (
    t,
  ) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide);
    await t.tap(collectButton);
    await t.pumpAndSettle();
    expect(find.text('Confirmer l’encaissement'), findsOneWidget);
    expect(find.text('Frais réglés'), findsOneWidget);
    expect(find.text('En dollars'), findsOneWidget);
    await t.tap(spaced('Encaisser 120 \$'));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(h.recorder.records, hasLength(1));
    // M10 : la page de fin ; le numéro n'est pas encore descendu.
    expect(find.text('Paiement encaissé'), findsOneWidget);
    expect(find.textContaining('Reçu en attente de numéro ·'), findsOneWidget);
    // R10 : au retour, le compte reçoit l'id du versement.
    await t.tap(find.text('Retour au compte'));
    await t.pumpAndSettle();
    expect(find.text('compte'), findsOneWidget);
    expect(h.returned, 'pay-1');
    expect(
      h.recorder.records.single.settled.amountIn('USD')?.amountInCents,
      12000,
    );
  });

  testWidgets('un montant au-delà du reste retient « Encaisser »', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide);
    await t.enterText(find.byType(TextField).first, '245');
    await t.pumpAndSettle();
    expect(
      find.text('Un montant est vide ou dépasse ce qui reste'),
      findsOneWidget,
    );
  });

  testWidgets('un acompte dit ce qu’il restera, « Tout » l’efface', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide);
    // La scolarité ne propose que sa part échue : 80 \$ sur 240 \$.
    expect(spaced('Acompte : il restera 160 \$ sur ce frais.'), findsOneWidget);

    await t.enterText(find.byType(TextField).last, '25');
    await t.pumpAndSettle();
    expect(
      spaced('Acompte : il restera 15 \$ sur cette tranche.'),
      findsOneWidget,
    );
    final all = find.ancestor(
      of: spaced('Tout : 40 \$'),
      matching: find.byType(OutlinedButton),
    );
    bool? chosen() => t
        .widget<Semantics>(
          find.ancestor(of: all, matching: find.byType(Semantics)).first,
        )
        .properties
        .selected;
    expect(chosen(), isFalse);

    await t.tap(all);
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
    expect(chosen(), isTrue);
    expect(find.textContaining('sur cette tranche'), findsNothing);
  });

  testWidgets('un montant refusé n’est pas un acompte', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide);
    for (final typed in ['0', '245']) {
      await t.enterText(find.byType(TextField).first, typed);
      await t.pumpAndSettle();
      expect(find.textContaining('sur ce frais'), findsNothing);
    }
  });

  testWidgets('un montant illisible ne vaut jamais « Tout »', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide);
    await t.enterText(find.byType(TextField).first, '50.1234');
    await t.pumpAndSettle();
    expect(
      find.text('Un montant est vide ou dépasse ce qui reste'),
      findsOneWidget,
    );
    // Les lettres et symboles ne s'écrivent pas : « 50\$ » reste 50.
    await t.enterText(find.byType(TextField).first, '50\$');
    await t.pumpAndSettle();
    expect(spaced('90 \$'), findsWidgets);
  });

  testWidgets('le reste a changé entre-temps : rien ne s’écrit', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide);
    await t.tap(collectButton);
    await t.pumpAndSettle();
    // Un versement du poste voisin est descendu pendant la vérification.
    h.repository.answer = Right(josue(settled: true));
    await t.tap(spaced('Encaisser 120 \$'));
    await t.pumpAndSettle();
    expect(h.recorder.records, isEmpty);
    expect(find.textContaining('vient de changer'), findsOneWidget);
  });

  testWidgets('pas de mobile money au guichet (arbitrage 18/12)', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide);
    expect(find.text('Mobile money'), findsNothing);
  });

  testWidgets('Q5 : argent donné, la monnaie à rendre', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide);
    await t.tap(find.text('Calculer la monnaie à rendre'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).last, '150');
    await t.pumpAndSettle();
    expect(spaced('Monnaie à rendre · 30 \$'), findsOneWidget);
    expect(h.recorder.records, isEmpty);
  });

  testWidgets('un refus d’écriture se dit, rien n’est encaissé', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    h.recorder.answer = const Left(StorageFailure('disque plein'));
    await h.pump(t, window: wide);
    await t.tap(collectButton);
    await t.pumpAndSettle();
    await t.tap(spaced('Encaisser 120 \$'));
    await t.pumpAndSettle();
    expect(
      find.text(
        'L’encaissement n’a pas été enregistré. Rien n’a été encaissé.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('R11 : quitter un encaissement commencé demande', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide);
    await t.tap(find.byTooltip('Fermer l’encaissement'));
    await t.pumpAndSettle();
    expect(find.text('Abandonner cet encaissement ?'), findsOneWidget);
    await t.tap(find.text('Continuer l’encaissement'));
    await t.pumpAndSettle();
    expect(find.text('compte'), findsNothing);
    await t.tap(find.byTooltip('Fermer l’encaissement'));
    await t.pumpAndSettle();
    await t.tap(find.text('Abandonner'));
    await t.pumpAndSettle();
    expect(find.text('compte'), findsOneWidget);
    expect(h.recorder.records, isEmpty);
  });

  testWidgets('rien de coché : on sort sans question', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide, preset: const CollectNothing());
    await t.tap(find.byTooltip('Fermer l’encaissement'));
    await t.pumpAndSettle();
    expect(find.text('compte'), findsOneWidget);
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('téléphone 360, texte ×$scale : sans débordement', (t) async {
      final h = CollectHarness();
      addTearDown(h.dispose);
      await h.pump(t, window: phone, textScale: scale);
      await t.tap(find.textContaining('FC · Francs').first);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }

  for (final size in [
    const Size(600, 3200),
    const Size(800, 3000),
    const Size(1024, 2800),
    const Size(1920, 2400),
  ]) {
    testWidgets('format ${size.width.toInt()} : sans débordement', (t) async {
      final h = CollectHarness();
      addTearDown(h.dispose);
      await h.pump(t, window: size, textScale: 1.3);
      await t.tap(find.textContaining('FC · Francs').first);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }

  group('le minerval se coche en une fois', () {
    testWidgets('100 \$ : T1 soldée, 20 \$ sur T2, vérifiés avant d’écrire', (
      t,
    ) async {
      final h = CollectHarness();
      addTearDown(h.dispose);
      await h.pump(t, window: wide);
      expect(find.text('Frais de scolarité'), findsOneWidget);
      await t.enterText(find.byType(TextField).first, '100');
      await t.pumpAndSettle();
      expect(spaced('soldée   80 \$'), findsOneWidget);
      expect(spaced('acompte · reste 60 \$   20 \$'), findsOneWidget);
      expect(spaced('reste 80 \$'), findsOneWidget);
      expect(find.text('Scolarité · T1 + T2'), findsOneWidget);
      await t.tap(collectButton);
      await t.pumpAndSettle();
      expect(find.text('Frais de scolarité · tranche 1'), findsOneWidget);
      expect(find.text('Frais de scolarité · tranche 2'), findsOneWidget);
      expect(find.text('Frais de scolarité · tranche 3'), findsNothing);
    });

    testWidgets('passer en francs garde le montant à régler', (t) async {
      final h = CollectHarness();
      addTearDown(h.dispose);
      await h.pump(t, window: wide);
      await t.enterText(find.byType(TextField).first, '100');
      await t.pumpAndSettle();
      await t.tap(find.textContaining('FC · Francs').first);
      await t.pumpAndSettle();
      expect(
        spaced('100 \$ × 2 850 = 285 000 FC', contains: true),
        findsOneWidget,
      );
    });

    testWidgets('« Encaisser ce frais » propose tout le reste', (t) async {
      final h = CollectHarness();
      addTearDown(h.dispose);
      await h.pump(t, window: wide, preset: const CollectFee('sco'));
      expect(spaced('240 \$'), findsWidgets);
      expect(find.text('Scolarité · T1 + T2 + T3'), findsOneWidget);
    });
  });
}
