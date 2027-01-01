import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';

/// Ce qui part avec le client, et ce qui lui sera remis au réassort (R5).
class CartDelivery {
  /// Par ligne du panier, la quantité remise à l'encaissement.
  final Map<String, int> _delivered;

  final Map<String, int> _later;

  const CartDelivery._(this._delivered, this._later);

  /// Les lignes se servent dans l'ordre du panier. Un article hors stock, ou
  /// jamais compté ni reçu, est remis tout de suite (O3).
  factory CartDelivery.of(BoutiqueCart cart, BoutiqueStock stock) {
    final left = <(String, String?), int>{};
    final delivered = <String, int>{};
    for (final line in cart.lines) {
      if (!controls(line.article, stock)) {
        delivered[line.key] = line.quantity;
        continue;
      }
      final key = (line.article.stockProductId, line.size);
      final available =
          left[key] ?? stock.levelOf(line.article, line.size).available;
      final given = available < line.quantity ? available : line.quantity;
      delivered[line.key] = given;
      left[key] = available - given;
    }
    return CartDelivery._(delivered, {
      for (final line in cart.lines)
        line.key: line.quantity - delivered[line.key]!,
    });
  }

  /// Le stock de l'article se surveille-t-il à la caisse ?
  static bool controls(BoutiqueArticle article, BoutiqueStock stock) =>
      article.stockTracked && stock.isOpened(article);

  int deliveredOf(String lineKey) => _delivered[lineKey] ?? 0;

  int laterOf(String lineKey) => _later[lineKey] ?? 0;

  int get laterCount => _later.values.fold(0, (sum, n) => sum + n);
}
