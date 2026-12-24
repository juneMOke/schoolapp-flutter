import 'package:equatable/equatable.dart';

/// Les gestes qui changent le stock depuis la tablette.
enum StockGestureKind {
  reception('RECEPTION'),
  inventory('INVENTORY'),
  opening('OPENING');

  final String wire;

  const StockGestureKind(this.wire);

  static StockGestureKind? fromWire(String? wire) {
    for (final kind in values) {
      if (kind.wire == wire) return kind;
    }
    return null;
  }
}

/// Pourquoi le compte ne tombe pas juste.
enum InventoryGapReason {
  damaged('DAMAGED'),
  lostOrStolen('LOST_OR_STOLEN'),
  previousCountError('PREVIOUS_COUNT_ERROR'),
  deliveredWithoutSale('DELIVERED_WITHOUT_SALE');

  final String wire;

  const InventoryGapReason(this.wire);
}

/// Une taille d'un geste. [quantity] est ce qui est reçu, ou ce qui est
/// compté ; [expected] n'existe que pour un inventaire.
class StockGestureSize extends Equatable {
  final String? size;
  final int quantity;
  final int? expected;

  const StockGestureSize({this.size, required this.quantity, this.expected});

  int get gap => expected == null ? 0 : quantity - expected!;

  Map<String, dynamic> toJson(StockGestureKind kind) => {
    'size': size,
    if (kind == StockGestureKind.reception)
      'quantity': quantity
    else ...{
      if (kind == StockGestureKind.inventory) 'expected': expected ?? 0,
      'counted': quantity,
    },
  };

  static StockGestureSize? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final quantity = raw['quantity'] ?? raw['counted'];
    if (quantity is! num) return null;
    return StockGestureSize(
      size: raw['size'] as String?,
      quantity: quantity.toInt(),
      expected: (raw['expected'] as num?)?.toInt(),
    );
  }

  @override
  List<Object?> get props => [size, quantity, expected];
}

/// Une réception ou un comptage, prêt à enregistrer.
class StockGestureDraft extends Equatable {
  final StockGestureKind kind;
  final String articleId;
  final String productId;
  final String articleLabel;
  final String? supplier;
  final InventoryGapReason? reason;
  final List<StockGestureSize> sizes;

  const StockGestureDraft({
    required this.kind,
    required this.articleId,
    required this.productId,
    required this.articleLabel,
    this.supplier,
    this.reason,
    required this.sizes,
  });

  bool get hasGap => sizes.any((size) => size.gap != 0);

  /// Un écart et un comptage de départ sont réservés à la direction.
  bool get needsAdjustRight =>
      kind == StockGestureKind.opening ||
      (kind == StockGestureKind.inventory && hasGap);

  bool get missesReason =>
      kind == StockGestureKind.inventory && hasGap && reason == null;

  @override
  List<Object?> get props => [
    kind,
    articleId,
    productId,
    articleLabel,
    supplier,
    reason,
    sizes,
  ];
}
