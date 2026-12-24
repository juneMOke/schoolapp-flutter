import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';

/// Le tableau de bord tel que le serveur le calcule : l'écran l'affiche, il
/// n'additionne et ne convertit rien.
class ShopDashboard extends Equatable {
  final DateTime situationAt;
  final ShopPeriod period;
  final DateTime from;
  final DateTime to;

  /// `null` pour l'année : rien à comparer.
  final DateTime? comparedFrom;
  final DateTime? comparedTo;
  final ShopTiles tiles;
  final ShopTodo todo;
  final List<ShopRhythm> rhythm;
  final List<({ArticleFamily family, int quantity})> families;
  final List<ShopTopArticle> topArticles;
  final List<({String size, int quantity})> sizes;

  /// Une photo gardée par l'appareil, pas une réponse fraîche.
  final bool fromCache;

  const ShopDashboard({
    required this.situationAt,
    required this.period,
    required this.from,
    required this.to,
    required this.comparedFrom,
    required this.comparedTo,
    required this.tiles,
    required this.todo,
    required this.rhythm,
    required this.families,
    required this.topArticles,
    required this.sizes,
    this.fromCache = false,
  });

  ShopDashboard cached() => ShopDashboard(
    situationAt: situationAt,
    period: period,
    from: from,
    to: to,
    comparedFrom: comparedFrom,
    comparedTo: comparedTo,
    tiles: tiles,
    todo: todo,
    rhythm: rhythm,
    families: families,
    topArticles: topArticles,
    sizes: sizes,
    fromCache: true,
  );

  bool get hasComparison => comparedFrom != null && comparedTo != null;

  /// Rien vendu ni annulé : une période où tout est annulé a encore à dire.
  bool get isEmpty => tiles.saleCount == 0 && todo.cancelledCount == 0;

  @override
  List<Object?> get props => [
    situationAt,
    period,
    from,
    to,
    comparedFrom,
    comparedTo,
    tiles,
    todo,
    rhythm,
    families,
    topArticles,
    sizes,
    fromCache,
  ];
}

class ShopTiles extends Equatable {
  /// Une entrée par caisse, jamais additionnées (R1).
  final List<Money> revenue;
  final int saleCount;
  final int articleCount;
  final int studentCount;

  /// États actuels : ils ignorent la période (R3).
  final int toDeliverArticles;
  final int toDeliverSales;
  final int outOfStock;
  final int lowStock;

  const ShopTiles({
    required this.revenue,
    required this.saleCount,
    required this.articleCount,
    required this.studentCount,
    required this.toDeliverArticles,
    required this.toDeliverSales,
    required this.outOfStock,
    required this.lowStock,
  });

  @override
  List<Object?> get props => [
    revenue,
    saleCount,
    articleCount,
    studentCount,
    toDeliverArticles,
    toDeliverSales,
    outOfStock,
    lowStock,
  ];
}

/// « À traiter » (R6).
class ShopTodo extends Equatable {
  final int overdueDeliveries;
  final int outOfStockCount;

  /// Les trois premières ruptures ; [outOfStockCount] les compte toutes.
  final List<({String label, String? size})> outOfStockItems;
  final int cancelledCount;
  final List<String> cancelledReasonCodes;
  final int inventoryGaps;
  final int anomalies;

  const ShopTodo({
    required this.overdueDeliveries,
    required this.outOfStockCount,
    required this.outOfStockItems,
    required this.cancelledCount,
    required this.cancelledReasonCodes,
    required this.inventoryGaps,
    required this.anomalies,
  });

  bool get isEmpty =>
      overdueDeliveries == 0 &&
      outOfStockCount == 0 &&
      cancelledCount == 0 &&
      inventoryGaps == 0 &&
      anomalies == 0;

  @override
  List<Object?> get props => [
    overdueDeliveries,
    outOfStockCount,
    outOfStockItems,
    cancelledCount,
    cancelledReasonCodes,
    inventoryGaps,
    anomalies,
  ];
}

/// Le rythme d'une caisse. « Aujourd'hui » porte les sept derniers jours : la
/// somme des barres y dépasse [totalInCents].
class ShopRhythm extends Equatable {
  final String currency;
  final int totalInCents;
  final int previousInCents;
  final bool weekly;
  final List<ShopBar> bars;

  const ShopRhythm({
    required this.currency,
    required this.totalInCents,
    required this.previousInCents,
    required this.weekly,
    required this.bars,
  });

  /// L'évolution en %, `null` quand il n'y a rien à comparer.
  int? get trendPercent => previousInCents <= 0
      ? null
      : ((totalInCents - previousInCents) * 100 / previousInCents).round();

  @override
  List<Object?> get props => [
    currency,
    totalInCents,
    previousInCents,
    weekly,
    bars,
  ];
}

class ShopBar extends Equatable {
  final DateTime from;
  final DateTime to;
  final int amountInCents;
  final int cancelledInCents;

  const ShopBar({
    required this.from,
    required this.to,
    required this.amountInCents,
    required this.cancelledInCents,
  });

  @override
  List<Object?> get props => [from, to, amountInCents, cancelledInCents];
}

class ShopTopArticle extends Equatable {
  final String articleId;
  final String label;
  final ArticleFamily? family;
  final int quantity;

  const ShopTopArticle({
    required this.articleId,
    required this.label,
    required this.family,
    required this.quantity,
  });

  @override
  List<Object?> get props => [articleId, label, family, quantity];
}
