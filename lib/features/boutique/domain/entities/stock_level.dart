import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Ce que l'écran dit d'un stock.
enum StockState { notOpened, outOfStock, low, available }

/// Le stock d'un produit dans une taille (contrat Boutique v2 §2).
class StockLevel extends Equatable {
  final String productId;

  /// `null` : article sans taille.
  final String? size;

  /// En rayon, jamais négatif ; ce qui manque est dans [overdrawn].
  final int onHand;

  /// Payé, pas encore remis.
  final int reserved;

  /// Remis au-delà du stock connu ; la réception suivante le résorbe.
  final int overdrawn;

  /// Faux tant que le produit n'a ni comptage ni réception : il se vend alors
  /// sans contrôle de stock, remis tout de suite.
  final bool opened;

  /// Dernier comptage (ISO-8601 UTC), `null` si jamais compté.
  final String? countedAt;

  const StockLevel({
    required this.productId,
    this.size,
    this.onHand = 0,
    this.reserved = 0,
    this.overdrawn = 0,
    this.opened = false,
    this.countedAt,
  });

  int get available => math.max(0, onHand - reserved);

  StockState stateFor(int alertThreshold) {
    if (!opened) return StockState.notOpened;
    if (available == 0) return StockState.outOfStock;
    return available <= alertThreshold ? StockState.low : StockState.available;
  }

  /// Le niveau après une entrée ou une sortie du rayon.
  StockLevel moved({int physical = 0, int reserved = 0, bool? opened}) {
    final net = onHand - overdrawn + physical;
    return StockLevel(
      productId: productId,
      size: size,
      onHand: math.max(0, net),
      overdrawn: math.max(0, -net),
      reserved: math.max(0, this.reserved + reserved),
      opened: opened ?? this.opened,
      countedAt: countedAt,
    );
  }

  /// Le niveau après un comptage : il fait foi, le réservé ne bouge pas.
  StockLevel counted(int value, String at) => StockLevel(
    productId: productId,
    size: size,
    onHand: math.max(0, value),
    reserved: reserved,
    opened: true,
    countedAt: at,
  );

  @override
  List<Object?> get props => [
    productId,
    size,
    onHand,
    reserved,
    overdrawn,
    opened,
    countedAt,
  ];
}
