import 'package:flutter/gestures.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/finance_eye_button.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_payment_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';

import 'cashier_account_harness.dart';

void main() {
  const desk = Size(1280, 2600);
  const phone = Size(360, 4200);
  const nb = '\u00A0';

  testWidgets('bandeau D3 : élève, tuteur, trois totaux par devise', (t) async {
    final h = AccountHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: desk);
    verify(() => h.year.add(const AcademicYearContextRequested())).called(1);
    expect(find.text('Compte élève · 1ère primaire'), findsOneWidget);
    expect(find.text('BANZA KASONGO Josué'), findsWidgets);
    expect(find.text('GO-26-0114'), findsOneWidget);
    expect(find.text('Banza Wembo Sarah · +243 84 598 3765'), findsOneWidget);
    expect(find.text('Appeler'), findsOneWidget);
    expect(find.text('300$nb\$'), findsOneWidget);
    expect(find.text('280$nb\$'), findsOneWidget);
    expect(find.text('15 % du total'), findsOneWidget);
  });

  testWidgets('D4 : deux retards, 120 \$ à régler, prochaines échéances', (
    t,
  ) async {
    final h = AccountHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: desk);
    expect(find.text('Où en est Josué ?'), findsOneWidget);
    expect(find.text('Josué a 2 paiements en retard.'), findsOneWidget);
    expect(
      find.text('Attendue le 1er sept. · depuis 4 jours'),
      findsNWidgets(2),
    );
    expect(find.text('Encaisser ces retards'), findsOneWidget);
    expect(find.text('Le 15 janv. · dans 4 mois'), findsOneWidget);
    expect(find.text('Le 15 avr. · dans 7 mois'), findsOneWidget);
  });

  testWidgets('D5 et D6 : frais, tranches, frise des reçus', (t) async {
    final h = AccountHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: desk);
    expect(find.text('Frais de l’élève'), findsOneWidget);
    expect(find.text('Soldé'), findsNWidgets(2));
    expect(find.text('À régler'), findsNWidgets(2));
    expect(find.text('À venir'), findsNWidgets(2));
    expect(find.text('Payée'), findsNWidgets(3));
    expect(find.text('Reçu FA-2026-0125'), findsOneWidget);
    expect(find.text('jeudi 3 septembre 2026'), findsOneWidget);
    // L'étiquette d'un reçu porte le nom court du frais (maquette).
    expect(find.text('Inscription · soldé'), findsOneWidget);
  });

  testWidgets('les derniers paiements passent avant les frais', (t) async {
    final h = AccountHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: desk);
    expect(
      t.getTopLeft(find.text('Derniers paiements')).dy,
      lessThan(t.getTopLeft(find.text('Frais de l’élève')).dy),
    );
  });

  testWidgets('survoler un reçu remplit son œil ; en sortir le vide', (
    t,
  ) async {
    final h = AccountHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: const Size(1280, 2400));
    final receipt = find.text('Reçu FA-2026-0125');
    bool filled() => t
        .widget<FinanceEyeButton>(
          find
              .descendant(
                of: find.ancestor(
                  of: receipt,
                  matching: find.byType(AccountPaymentTile),
                ),
                matching: find.byType(FinanceEyeButton),
              )
              .first,
        )
        .hovered!;
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await t.pump();
    expect(filled(), isFalse);
    await mouse.moveTo(t.getCenter(receipt));
    await t.pumpAndSettle();
    expect(filled(), isTrue);
    await mouse.moveTo(Offset.zero);
    await t.pumpAndSettle();
    expect(filled(), isFalse);
  });

  for (final (w, scale) in [(1024.0, 1.3), (1024.0, 1.0), (800.0, 1.3)]) {
    testWidgets('bandeau ${w.toInt()} ×$scale : le contact sous le nom', (
      t,
    ) async {
      final h = AccountHarness();
      addTearDown(h.dispose);
      await h.pump(t, window: Size(w, 1400), textScale: scale);
      final name = t.getRect(find.text('BANZA KASONGO Josué').last);
      expect(
        t.getRect(find.text('Appeler')).top,
        greaterThanOrEqualTo(name.bottom),
      );
    });
  }

  testWidgets('soldé : le merci au parent', (t) async {
    final h = AccountHarness(answer: Right(josue(settled: true)));
    addTearDown(h.dispose);
    await h.pump(t, window: desk);
    expect(
      find.textContaining('Plus rien à encaisser pour cet élève'),
      findsOneWidget,
    );
    expect(find.text('Encaisser ces retards'), findsNothing);
  });

  testWidgets('élève absent de l’année : le dire, revenir', (t) async {
    final h = AccountHarness(answer: const Left(NotFoundFailure()));
    addTearDown(h.dispose);
    await h.pump(t, window: desk);
    expect(
      find.text('Cet élève n’est pas inscrit sur l’année affichée.'),
      findsOneWidget,
    );
  });

  testWidgets('I7 : l’œil d’un frais ouvre ses versements', (t) async {
    final h = AccountHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: const Size(1280, 1600));
    final eyes = find.byTooltip('Voir les versements de ce frais');
    expect(eyes, findsWidgets);
    await t.tap(eyes.first);
    await t.pumpAndSettle();
    expect(find.text('Reçu FA-2026-0146'), findsWidgets);
    expect(find.text('Fermer'), findsOneWidget);
    await t.tap(find.text('Fermer'));
    await t.pumpAndSettle();
    expect(find.text('Fermer'), findsNothing);
  });

  testWidgets('un frais sans versement le dit', (t) async {
    final h = AccountHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: const Size(1280, 1600));
    final eyes = find.byTooltip('Voir les versements de ce frais');
    await t.tap(eyes.at(2));
    await t.pumpAndSettle();
    expect(
      find.text('Aucun versement sur ce frais pour l’instant.'),
      findsOneWidget,
    );
    expect(find.text('Encaisser ce frais'), findsOneWidget);
  });

  testWidgets('volet d’un frais : téléphone 360, texte ×1,3', (t) async {
    final h = AccountHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: const Size(360, 740), textScale: 1.3);
    final eyes = find.byTooltip('Voir les versements de ce frais');
    await t.ensureVisible(eyes.first);
    await t.pumpAndSettle();
    await t.tap(eyes.first);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('Reçu FA-2026-0146'), findsWidgets);
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('téléphone 360, texte ×$scale : sans débordement', (t) async {
      final h = AccountHarness();
      addTearDown(h.dispose);
      await h.pump(t, window: phone, textScale: scale);
      expect(t.takeException(), isNull);
      expect(find.text('Encaisser ces retards'), findsOneWidget);
    });
  }

  for (final size in [
    const Size(600, 3200),
    const Size(800, 3000),
    const Size(1024, 2800),
    const Size(1920, 2400),
  ]) {
    testWidgets('format ${size.width.toInt()} : sans débordement', (t) async {
      final h = AccountHarness();
      addTearDown(h.dispose);
      await h.pump(t, window: size, textScale: 1.3);
      expect(t.takeException(), isNull);
    });
  }
}
