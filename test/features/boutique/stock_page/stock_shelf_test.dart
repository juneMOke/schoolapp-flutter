import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_address.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/price_input.dart';

import 'stock_demo.dart';
import 'stock_page_harness.dart';

void main() {
  test('les nombres de la maquette (R4)', () {
    expect(demoShelf.available, 186);
    expect(demoShelf.countOf(StockTile.outOfStock), 2);
    expect(demoShelf.countOf(StockTile.low), 3);
    expect(demoShelf.countOf(StockTile.reserved), 9);
    expect(demoShelf.tracked, 5);
    expect(demoShelf.untracked, 3);
  });

  test('un article retiré sort des ruptures, son réservé compte encore', () {
    final shelf = StockShelf(
      articles: [
        article(
          'polo',
          'Polo',
          ArticleFamily.uniforme,
          price: 1000,
          sizes: SizeScheme.letter,
          active: false,
        ),
        article('acte', 'Acte', ArticleFamily.actes, price: 1, tracked: false),
      ],
      stock: BoutiqueStock(levelsOf('polo', [('S', 0, 2)])),
    );
    expect(shelf.countOf(StockTile.outOfStock), 0);
    expect(shelf.countOf(StockTile.reserved), 2);
    expect(shelf.countable, isEmpty);
    expect(shelf.articles.last.id, 'polo');
  });

  test('reçu mais jamais compté : le prochain comptage est un départ', () {
    final polo = article('polo', 'Polo', ArticleFamily.uniforme, price: 1);
    final shelf = StockShelf(
      articles: [polo],
      stock: BoutiqueStock(levelsOf('polo', [(null, 5, 0)], countedAt: null)),
    );
    expect(shelf.needsOpening(polo), isTrue);
    expect(shelf.settingsLocked(polo), isTrue);
  });

  test('l\'adresse retient onglet, affichage et filtres, et les rend', () {
    final source = BoutiqueStockCubit(FakeStockRepository())
      ..setTab(BoutiqueStockTab.movements)
      ..setAsList(true)
      ..setFamily(ArticleFamily.actes)
      ..toggleTile(StockTile.low)
      ..setQuery('polo');
    final params = BoutiqueStockAddress.toParams(source.state);
    final target = BoutiqueStockCubit(FakeStockRepository());
    BoutiqueStockAddress.apply(target, params);
    expect(target.state, source.state);
    BoutiqueStockAddress.apply(target, const {'onglet': 'x', 'filtre': '?'});
    expect(
      BoutiqueStockAddress.toParams(target.state).values,
      everyElement(isNull),
    );
  });

  test('un prix se tape avec une virgule ou un point, zéro est un prix', () {
    expect(PriceInput.parse('7,5'), 750);
    expect(PriceInput.parse('7.05'), 705);
    expect(PriceInput.parse('0'), 0);
    expect(PriceInput.parse(''), isNull);
    expect(PriceInput.format(750), '7,50');
  });
}
