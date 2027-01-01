import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';

enum StockMovementKind {
  reception('RECEPTION'),
  inventory('INVENTORY'),
  opening('OPENING'),
  articleCreated('ARTICLE_CREATED'),
  articleUpdated('ARTICLE_UPDATED'),
  pricesChanged('PRICES_CHANGED'),
  articleRetired('ARTICLE_RETIRED'),
  articleRestored('ARTICLE_RESTORED'),

  /// Un geste que cette version ne connaît pas : il se lit, sans détail.
  unknown('');

  final String wire;

  const StockMovementKind(this.wire);

  static StockMovementKind fromWire(Object? wire) =>
      values.firstWhere((kind) => kind.wire == wire, orElse: () => unknown);
}

class MovementSize extends Equatable {
  final String? size;
  final int? delta;
  final int? expected;
  final int? counted;

  const MovementSize({this.size, this.delta, this.expected, this.counted});

  @override
  List<Object?> get props => [size, delta, expected, counted];
}

class MovementPrice extends Equatable {
  final String? levelId;
  final int? oldInCents;
  final int? newInCents;

  const MovementPrice({this.levelId, this.oldInCents, this.newInCents});

  @override
  List<Object?> get props => [levelId, oldInCents, newInCents];
}

/// Une ligne de l'onglet Mouvements.
class StockMovement extends Equatable {
  final String id;
  final StockMovementKind kind;
  final DateTime occurredAt;
  final String articleId;
  final String label;
  final SizeScheme sizeScheme;
  final String? authorName;
  final String? supplier;
  final String? reasonCode;

  /// Reçu, ou écart d'un inventaire. `null` : rien à signer (stock de départ,
  /// changement du catalogue).
  final int? delta;
  final List<MovementSize> sizes;
  final List<MovementPrice> prices;

  /// Le comptage a été pris en compte, mais il ne tombait pas sur le calcul
  /// du serveur.
  final String? anomaly;

  const StockMovement({
    required this.id,
    required this.kind,
    required this.occurredAt,
    required this.articleId,
    required this.label,
    this.sizeScheme = SizeScheme.none,
    this.authorName,
    this.supplier,
    this.reasonCode,
    this.delta,
    this.sizes = const [],
    this.prices = const [],
    this.anomaly,
  });

  @override
  List<Object?> get props => [
    id,
    kind,
    occurredAt,
    articleId,
    label,
    sizeScheme,
    authorName,
    supplier,
    reasonCode,
    delta,
    sizes,
    prices,
    anomaly,
  ];
}

class StockMovementPage extends Equatable {
  final int total;
  final int page;
  final List<StockMovement> items;

  const StockMovementPage({
    required this.total,
    required this.page,
    required this.items,
  });

  @override
  List<Object?> get props => [total, page, items];
}
