import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_bottom_bar.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_paper.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';
import 'pos_fixtures.dart';
import 'pos_harness.dart';
import 'pos_page_harness.dart';

const _wide = Size(1280, 900);
const _phone = Size(360, 740);

/// Le montant se lit quelle que soit l'espace qui le sépare de sa devise.
Finder _collect(String amount) =>
    find.textContaining(RegExp('^Encaisser $amount\\s\\\$\$'));

void main() {
  late Database db;

  setUpAll(() async {
    registerPosFallbacks();
    db = await openFullOfflineDb();
  });
  tearDownAll(() => db.close());

  PosPageHarness harness({BoutiqueCart cart = const BoutiqueCart()}) {
    final page = PosPageHarness(db: db)..pos.store.saved = cart;
    addTearDown(page.dispose);
    return page;
  }

  BoutiqueCart cart() => const BoutiqueCart()
      .add(poloArticle, quantities: const {'AGE_4': 1}, keyOf: () => 'k0')
      .add(journalArticle, quantities: const {null: 1}, keyOf: () => 'k1');

  for (final (size, scale) in const [
    (Size(360, 740), 1.0),
    (Size(360, 740), 1.3),
    (Size(740, 360), 1.0),
    (Size(600, 960), 1.0),
    (Size(960, 600), 1.0),
    (Size(1280, 800), 1.0),
    (Size(1280, 800), 1.3),
    (Size(1440, 900), 1.0),
    (Size(1920, 1080), 1.0),
  ]) {
    testWidgets('tient à $size, texte ×$scale, panier rempli', (tester) async {
      await harness(cart: cart()).pump(tester, window: size, textScale: scale);
      expect(tester.takeException(), isNull);

      final side = find.byType(PosBottomBar).evaluate().isEmpty;
      expect(side, size.width >= 1280);
      if (!side) {
        await tester.tap(find.text('Voir le panier'));
        await tester.pumpAndSettle();
        expect(find.text('Polo Lacoste'), findsWidgets);
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('une taille en rupture se vend, à remettre', (tester) async {
    await harness().pump(tester, window: _wide);
    await tester.tap(find.text('Polo Lacoste'));
    await tester.pumpAndSettle();
    expect(find.text('Rupture · vendable, à remettre'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    expect(find.text('0 disponible · 1 à remettre'), findsOneWidget);

    await tester.tap(find.text('Ajouter 1 au panier'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 à remettre'), findsOneWidget);
    expect(find.text('Il manque : 1 ligne sans élève ni niveau'), findsOne);
  });

  testWidgets('l\'élève désigné fixe le prix de la ligne', (tester) async {
    await harness(cart: cart()).pump(tester, window: _wide);
    await tester.tap(find.text('Élève').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('6e A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('KABONGO MWAMBA Daniel'));
    await tester.pumpAndSettle();

    expect(find.text('KABONGO MWAMBA Daniel · 6e A'), findsOneWidget);
    expect(_collect('15'), findsOneWidget);
  });

  for (final window in [_wide, _phone]) {
    testWidgets('encaisser jusqu\'au ticket, à $window', (tester) async {
      final page = harness(
        cart: const BoutiqueCart().add(
          journalArticle,
          quantities: const {null: 1},
          keyOf: () => 'k0',
        ),
      );
      await page.pump(tester, window: window);
      if (window == _phone) {
        await tester.tap(find.text('Voir le panier'));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(_collect('5'));
      await tester.tap(_collect('5'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(seconds: 2));

      verify(
        () => page.pos.record(
          cart: any(named: 'cart'),
          academicYearId: 'ay-1',
          expectedDue: const Money(500, 'USD'),
          cashierName: any(named: 'cashierName'),
        ),
      ).called(1);
      expect(find.text('Vente encaissée'), findsOneWidget);
      expect(find.byType(TicketPaper), findsOneWidget);

      await tester.tap(find.text('Nouvelle vente'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Vente encaissée'), findsNothing);
      expect(find.text('Panier vide'), findsWidgets);
    });
  }

  testWidgets('le retour du réseau garde la caisse et sa fenêtre', (
    tester,
  ) async {
    final page = harness(cart: cart());
    await page.pump(tester, window: _phone);
    await tester.tap(find.text('Voir le panier'));
    await tester.pumpAndSettle();
    await page.reloadYear(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Vider'), findsOneWidget);
    verify(() => page.pos.catalog(any())).called(1);
  });

  testWidgets('« Vider » demande avant d\'effacer', (tester) async {
    await harness(cart: cart()).pump(tester, window: _wide);
    await tester.tap(find.text('Vider'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Garder le panier'));
    await tester.pumpAndSettle();
    expect(find.text('Panier vide'), findsNothing);

    await tester.tap(find.text('Vider'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vider').last);
    await tester.pumpAndSettle();
    expect(find.text('Panier vide'), findsWidgets);
  });

  testWidgets('sans le droit d\'encaisser, le bouton cède la place', (
    tester,
  ) async {
    final page = PosPageHarness(db: db, permissions: const []);
    addTearDown(page.dispose);
    await page.pump(tester, window: _wide);

    expect(find.text('Encaisser'), findsNothing);
    expect(
      find.text('Votre compte ne permet pas d\'encaisser une vente.'),
      findsOneWidget,
    );
  });
}
