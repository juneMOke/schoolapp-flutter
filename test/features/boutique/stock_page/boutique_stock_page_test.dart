import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/local_stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/price_change.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/boutique_stock_content.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/inventory_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/reception_popin.dart';

import 'stock_demo.dart';
import 'stock_page_harness.dart';

void main() {
  late StockPageHarness h;
  setUp(() => h = StockPageHarness());
  tearDown(() => h.dispose());

  T cubit<T extends StateStreamableSource<Object?>>(WidgetTester tester) =>
      BlocProvider.of<T>(tester.element(find.byType(BoutiqueStockContent)));

  Finder field(int i) => find.byType(EditableText).at(i);

  testWidgets('les tuiles comptent et filtrent ; un second clic montre tout', (
    tester,
  ) async {
    await h.pump(tester);
    for (final n in ['186', '2', '3', '9']) {
      expect(find.text(n), findsWidgets);
    }
    await tapText(tester, 'En rupture');
    expect(find.text('Polo Lacoste'), findsOneWidget);
    expect(find.text('Journal de classe'), findsNothing);
    await tapText(tester, 'En rupture');
    expect(find.text('Journal de classe'), findsOneWidget);
  });

  testWidgets('la recherche ignore les accents et offre de tout montrer', (
    tester,
  ) async {
    await h.pump(tester);
    await tester.enterText(field(0), 'ecusson');
    await tester.pumpAndSettle();
    expect(find.text('Écusson brodé'), findsOneWidget);
    await tester.enterText(field(0), 'zzz');
    await tester.pumpAndSettle();
    await tapText(tester, 'Tout afficher');
    expect(find.text('Polo Lacoste'), findsOneWidget);
  });

  testWidgets('la caisse ne voit ni « Nouvel article » ni la saisie des prix', (
    tester,
  ) async {
    await h.pump(tester, perms: cashierPerms);
    expect(find.text('Nouvel article'), findsNothing);
    expect(find.text('Réception de stock'), findsOneWidget);
    await openTab(tester, 'Grille des prix');
    expect(find.text('Modifier les prix'), findsNothing);
    expect(find.textContaining('seule la Direction'), findsOneWidget);
  });

  testWidgets('réception : fournisseur et une quantité, puis enregistrée', (
    tester,
  ) async {
    await h.pump(tester, perms: cashierPerms);
    await tapText(tester, 'Réception');
    await tester.enterText(field(1), '12');
    await tester.pumpAndSettle();
    await tapText(tester, 'Enregistrer +12');
    expect(h.repo.gestures, isEmpty, reason: 'sans fournisseur');
    await tapText(tester, 'Sport Plus Kinshasa');
    await tapText(tester, 'Enregistrer +12');
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.byType(ReceptionPopin), findsNothing);
    final draft = h.repo.gestures.single;
    expect(draft.kind, StockGestureKind.reception);
    expect(draft.supplier, 'Sport Plus Kinshasa');
    expect(draft.sizes.single.quantity, 12);
    expect(h.repo.authors.single, 'MOKE Junior');
  });

  testWidgets(
    'hors ligne : on reçoit et on compte, le reste attend le réseau',
    (tester) async {
      await h.pump(tester, online: false);
      expect(find.textContaining('sont gardés et partiront'), findsOneWidget);
      await tapText(tester, 'Nouvel article');
      expect(find.text('Libellé'), findsNothing);
      await tapText(tester, 'Réception de stock');
      expect(find.byType(ReceptionPopin), findsOneWidget);
    },
  );

  testWidgets('inventaire : un écart arrête la caisse, pas la Direction', (
    tester,
  ) async {
    await h.pump(tester, perms: cashierPerms);
    await tapText(tester, 'Compter');
    await tester.enterText(field(1), '0');
    await tester.pumpAndSettle();
    await tapText(tester, 'Valider le comptage');
    expect(h.repo.gestures, isEmpty);

    await h.pump(tester);
    await tapText(tester, 'Compter');
    await tester.enterText(field(1), '0');
    await tester.pumpAndSettle();
    await tapText(tester, 'Valider le comptage');
    expect(h.repo.gestures, isEmpty, reason: 'sans motif');
    await tapText(tester, 'Perte ou vol');
    await tapText(tester, 'Valider le comptage');
    final draft = h.repo.gestures.single;
    expect(draft.kind, StockGestureKind.inventory);
    expect(draft.reason, InventoryGapReason.lostOrStolen);
    expect(draft.sizes.single.expected, 2);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  testWidgets('jamais compté : stock de départ, Direction seule', (
    tester,
  ) async {
    h.repo.shelfValue = StockShelf(
      articles: [
        article(
          'polo',
          'Polo Lacoste',
          ArticleFamily.uniforme,
          price: 1000,
          sizes: SizeScheme.letter,
        ),
      ],
    );
    await h.pump(tester, perms: cashierPerms);
    expect(find.text('Compter'), findsNothing);

    await h.pump(tester);
    await tapText(tester, 'Compter');
    expect(find.byType(InventoryPopin), findsOneWidget);
    expect(find.textContaining('théo.'), findsNothing);
    await tester.enterText(field(1), '5');
    await tester.pumpAndSettle();
    await tapText(tester, 'Valider le comptage');
    expect(h.repo.gestures, isEmpty, reason: 'toutes les tailles');
    for (final i in [2, 3, 4]) {
      await tester.enterText(field(i), '0');
    }
    await tester.pumpAndSettle();
    await tapText(tester, 'Valider le comptage');
    expect(h.repo.gestures.single.kind, StockGestureKind.opening);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  testWidgets('la mention sous le prix a toute la case, crayon compris', (
    tester,
  ) async {
    await h.pump(tester);
    await openTab(tester, 'Grille des prix');
    final mentions = find.text('selon le niveau');
    expect(mentions, findsWidgets);
    for (final element in mentions.evaluate()) {
      final text = element.renderObject! as RenderBox;
      expect(
        text.constraints.maxWidth,
        greaterThanOrEqualTo(
          AppDimensions.boutiqueStockGridField - AppSpacing.sm,
        ),
      );
    }
  });

  testWidgets('prix : Entrée descend, tout part ensemble', (tester) async {
    await h.pump(tester);
    await openTab(tester, 'Grille des prix');
    await tapText(tester, 'Modifier les prix');
    await tester.enterText(field(0), '11');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    final focused = tester.state<EditableTextState>(field(8));
    expect(focused.widget.focusNode.hasFocus, isTrue);
    await tester.enterText(field(8), '12');
    await tester.pumpAndSettle();
    expect(find.text('2 prix modifiés'), findsOneWidget);
    await tapText(tester, 'Vérifier et enregistrer');
    await tapText(tester, 'Enregistrer 2 prix');
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(h.repo.priced.single, const [
      PriceChange(
        cell: ('chem', 'p5'),
        expectedInCents: 800,
        priceInCents: 1100,
      ),
      PriceChange(
        cell: ('chem', 'p6'),
        expectedInCents: 800,
        priceInCents: 1200,
      ),
    ]);
    expect(cubit<PriceGridCubit>(tester).state.editing, isFalse);
  });

  testWidgets('prix changés ailleurs : la vérification reste, avec les '
      'prix actuels', (tester) async {
    h.repo.pricesFailure = const PricesChangedFailure({('chem', 'p5'): 900});
    await h.pump(tester);
    await openTab(tester, 'Grille des prix');
    await tapText(tester, 'Modifier les prix');
    await tester.enterText(field(0), '11');
    await tester.pumpAndSettle();
    await tapText(tester, 'Vérifier et enregistrer');
    await tapText(tester, 'Enregistrer 1 prix');
    expect(find.textContaining(RegExp(r'^9\s\$')), findsWidgets);
    h.repo.pricesFailure = null;
    await tapText(tester, 'Enregistrer 1 prix');
    expect(h.repo.priced.last.single.expectedInCents, 900);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  testWidgets('quitter l\'onglet avec des prix tapés pose la question', (
    tester,
  ) async {
    await h.pump(tester);
    await openTab(tester, 'Grille des prix');
    await tapText(tester, 'Modifier les prix');
    await tester.enterText(field(0), '11');
    await tester.pumpAndSettle();
    await openTab(tester, 'Mouvements');
    await tapText(tester, 'Continuer la saisie');
    expect(cubit<PriceGridCubit>(tester).state.changes, hasLength(1));
    await openTab(tester, 'Mouvements');
    await tapText(tester, 'Annuler les modifications');
    expect(cubit<PriceGridCubit>(tester).state.editing, isFalse);
    expect(find.text('Mouvements de stock'), findsOneWidget);
  });

  testWidgets('nouvel article : créé, puis éclairé dans la liste', (
    tester,
  ) async {
    await h.pump(tester);
    await tapText(tester, 'Nouvel article');
    await tester.enterText(field(1), 'short bleu');
    await tester.enterText(field(3), '7,5');
    await tester.pumpAndSettle();
    h.repo.shelfValue = StockShelf(
      articles: [
        ...demoArticles,
        article('new', 'Short bleu', ArticleFamily.uniforme, price: 750),
      ],
      stock: demoStock,
    );
    await tapText(tester, "Créer l'article");
    await tester.pumpAndSettle(const Duration(seconds: 2));
    final (write, verified) = h.repo.writes.single;
    expect(write.unitPriceInCents, 750);
    expect(verified, isFalse);
    expect(cubit<BoutiqueStockCubit>(tester).state.flash?.articleId, 'new');
  });

  testWidgets('envoi sans réponse : le suivant vérifie avant de créer', (
    tester,
  ) async {
    h.repo.saveFailure = const NetworkFailure('x');
    await h.pump(tester);
    await tapText(tester, 'Nouvel article');
    await tester.enterText(field(1), 'Short');
    await tester.enterText(field(3), '7');
    await tester.pumpAndSettle();
    await tapText(tester, "Créer l'article");
    h.repo.saveFailure = null;
    await tapText(tester, "Créer l'article");
    expect(h.repo.writes.map((w) => w.$2), [false, true]);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  testWidgets('retirer de la vente depuis la fiche', (tester) async {
    await h.pump(tester);
    await tapText(tester, 'Polo Lacoste');
    expect(find.textContaining('60 vendus'), findsOneWidget);
    await tapText(tester, 'Modifier');
    await tapText(tester, 'Retirer de la vente');
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(h.repo.retired, ['polo']);
  });

  testWidgets('catalogue vide : la Direction reprend l\'année passée', (
    tester,
  ) async {
    h.repo.shelfValue = StockShelf(articles: const []);
    await h.pump(tester, perms: cashierPerms);
    expect(find.text('Réception de stock'), findsNothing);
    expect(find.textContaining('Reprendre'), findsNothing);
    await h.pump(tester);
    await tapText(tester, 'Reprendre le catalogue de 2025-2026');
    expect(h.repo.carries, [('ay-0', 'ay-1')]);
    await tapText(tester, 'Fermer');
    expect(find.text('Polo Lacoste'), findsOneWidget);
  });

  testWidgets('un geste refusé par le serveur se voit, avec sa raison', (
    tester,
  ) async {
    h.repo.shelfValue = StockShelf(
      articles: demoArticles,
      stock: demoStock,
      gestures: [
        LocalStockGesture(
          id: 'g',
          kind: StockGestureKind.reception,
          articleId: 'polo',
          articleLabel: 'Polo Lacoste',
          recordedAt: DateTime.utc(2026, 9, 5),
          sizes: const [StockGestureSize(size: 'AGE_4', quantity: 6)],
          refused: true,
          refusedBecause: 'UNKNOWN_ARTICLE',
        ),
      ],
    );
    await h.pump(tester);
    expect(find.textContaining('Réception · Polo Lacoste (6)'), findsOneWidget);
  });

  testWidgets('403 : la page le dit, sans « Réessayer »', (tester) async {
    h.repo.shelfFailure = const UnauthorizedFailure();
    await h.pump(tester);
    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets('mouvements illisibles : le catalogue reste, l\'onglet le dit', (
    tester,
  ) async {
    h.repo.movementsFailure = const NetworkFailure('x');
    await h.pump(tester);
    expect(find.text('Polo Lacoste'), findsOneWidget);
    await openTab(tester, 'Mouvements');
    expect(find.text('Réessayer'), findsOneWidget);
    h.repo.movementsFailure = null;
    await tapText(tester, 'Réessayer');
    expect(find.text('dimanche 30 août 2026'), findsOneWidget);
    expect(find.textContaining('théorique 30, compté 28'), findsOneWidget);
    expect(find.textContaining('4 +6, 8 +6'), findsOneWidget);
  });

  testWidgets('avec les animations : la confirmation se ferme seule', (
    tester,
  ) async {
    await h.pump(tester, motion: true);
    await tapText(tester, 'Réception');
    await tester.enterText(field(1), '3');
    await tester.pumpAndSettle();
    await tapText(tester, 'Librairie Papyrus');
    await tapText(tester, 'Enregistrer +3');
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.byType(ReceptionPopin), findsNothing);
    expect(cubit<BoutiqueStockCubit>(tester).state.flash?.articleId, 'chem');
  });
}
