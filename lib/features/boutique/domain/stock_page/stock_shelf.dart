import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/export/csv_writer.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/local_stock_gesture.dart';

/// Les tuiles qui filtrent la liste (R4).
enum StockTile {
  outOfStock('rupture'),
  low('bas'),
  reserved('reserve'),

  /// Ruptures et stock bas ensemble : ce qu'ouvre le tableau de bord.
  watch('a-surveiller');

  final String key;

  const StockTile(this.key);

  static StockTile? fromKey(String? key) {
    for (final tile in values) {
      if (tile.key == key) return tile;
    }
    return null;
  }
}

/// Le catalogue de l'année et son stock, tels que la tablette les connaît :
/// ce que la page montre et compte.
///
/// Un article retiré de la vente reste visible, en fin de liste, mais il
/// n'entre ni dans les ruptures ni dans le stock bas : on ne le recommande
/// plus. Ce qu'il doit encore à un élève compte toujours dans le réservé.
class StockShelf extends Equatable {
  final List<BoutiqueArticle> articles;
  final BoutiqueStock stock;
  final List<LocalStockGesture> gestures;

  StockShelf({
    required List<BoutiqueArticle> articles,
    this.stock = const BoutiqueStock(),
    this.gestures = const [],
  }) : articles = [...articles]..sort(_compare);

  static int _compare(BoutiqueArticle a, BoutiqueArticle b) {
    if (a.active != b.active) return a.active ? -1 : 1;
    final family = _rank(a.family).compareTo(_rank(b.family));
    return family != 0
        ? family
        : _sortKey(a.label).compareTo(_sortKey(b.label));
  }

  /// « Écusson » se range à E.
  static String _sortKey(String label) =>
      CsvWriter.removeDiacritics(label.toLowerCase());

  static int _rank(ArticleFamily? family) =>
      family?.index ?? ArticleFamily.values.length;

  bool get isEmpty => articles.isEmpty;

  Iterable<BoutiqueArticle> get active => articles.where((a) => a.active);

  int get tracked => active.where((a) => a.stockTracked).length;
  int get untracked => active.where((a) => !a.stockTracked).length;

  /// Les articles qu'une réception ou un comptage peut viser.
  List<BoutiqueArticle> get countable => [
    for (final a in active)
      if (a.stockTracked) a,
  ];

  int get available => active.fold(0, (sum, a) => sum + stock.availableOf(a));

  int countOf(StockTile tile) =>
      articles.fold(0, (sum, a) => sum + tileCount(a, tile));

  /// Ce que l'article apporte au nombre d'une tuile : c'est aussi ce qui
  /// décide s'il est listé, les deux ne peuvent donc pas se contredire (A8).
  int tileCount(BoutiqueArticle a, StockTile tile) => switch (tile) {
    StockTile.reserved => stock.reservedOf(a),
    StockTile.watch =>
      tileCount(a, StockTile.outOfStock) + tileCount(a, StockTile.low),
    StockTile.outOfStock =>
      a.active ? stock.countOf(a, StockState.outOfStock) : 0,
    StockTile.low => a.active ? stock.countOf(a, StockState.low) : 0,
  };

  /// Jamais compté : le prochain comptage pose le stock de départ, même après
  /// une réception (contrat §2).
  bool needsOpening(BoutiqueArticle a) =>
      a.stockTracked && stock.levelsOf(a).every((l) => l.countedAt == null);

  /// Les réglages de stock ne changent plus après une réception ou un
  /// comptage, y compris ceux qui attendent d'être envoyés.
  bool settingsLocked(BoutiqueArticle a) => stock.isOpened(a);

  BoutiqueArticle? find(String id) {
    for (final a in articles) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  List<Object?> get props => [articles, stock, gestures];
}
