import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/pending_stock.dart';

/// Le stock de l'école, à lire article par article.
class BoutiqueStock extends Equatable {
  final Map<StockKey, StockLevel> levels;

  const BoutiqueStock([this.levels = const {}]);

  /// Le produit a-t-il un stock de départ (comptage ou réception) ?
  bool isOpened(BoutiqueArticle article) =>
      article.stockTracked &&
      levels.values.any(
        (level) => level.opened && level.productId == article.stockProductId,
      );

  /// Le niveau d'une taille. Une taille sans ligne d'un produit ouvert vaut 0.
  StockLevel levelOf(BoutiqueArticle article, String? size) =>
      levels[(article.stockProductId, size)] ??
      StockLevel(
        productId: article.stockProductId,
        size: size,
        opened: isOpened(article),
      );

  /// Un niveau par taille du barème, dans l'ordre d'affichage. Vide pour un
  /// article hors stock.
  List<StockLevel> levelsOf(BoutiqueArticle article) => article.stockTracked
      ? [
          for (final size in article.sizeScheme.stockKeys)
            levelOf(article, size),
        ]
      : const [];

  int availableOf(BoutiqueArticle article) =>
      levelsOf(article).fold(0, (sum, level) => sum + level.available);

  int reservedOf(BoutiqueArticle article) =>
      levelsOf(article).fold(0, (sum, level) => sum + level.reserved);

  /// Le nombre de tailles de l'article dans [state].
  int countOf(BoutiqueArticle article, StockState state) => levelsOf(
    article,
  ).where((level) => level.stateFor(article.alertThreshold) == state).length;

  @override
  List<Object?> get props => [levels];
}
