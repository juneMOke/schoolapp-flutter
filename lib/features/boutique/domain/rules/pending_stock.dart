import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';

/// La clé d'un stock : le produit et sa taille (`null` sans taille).
typedef StockKey = (String productId, String? size);

/// Un fait local que le serveur n'a pas encore pris en compte.
///
/// Les règles sont celles du serveur (contrat Boutique v2 §2), tenues par les
/// vecteurs partagés `stock-count-vectors.json`.
sealed class PendingStockFact {
  final StockKey key;

  /// L'heure du geste, en millisecondes : c'est elle qui ordonne les faits.
  final int atMs;

  const PendingStockFact(this.key, this.atMs);

  /// À heure égale : les mouvements, puis les réceptions, puis les comptages.
  /// Un comptage a donc déjà compté ce qui porte son heure.
  int get _rank;

  /// Une réception et un comptage ouvrent le stock de TOUT le produit.
  bool get _opens => false;

  StockLevel _applyTo(StockLevel level);

  /// Ce qui sort ou entre sans effet, si un comptage l'a déjà compté.
  int _unlessCounted(StockLevel level, int physical) {
    final counted = DateTime.tryParse(level.countedAt ?? '');
    final absorbed = counted != null && atMs <= counted.millisecondsSinceEpoch;
    return absorbed ? 0 : physical;
  }
}

/// Une vente : la part remise sort du rayon, le reste est réservé.
final class PendingSale extends PendingStockFact {
  final int quantity;
  final int delivered;

  const PendingSale(
    super.key,
    super.atMs, {
    required this.quantity,
    required this.delivered,
  });

  @override
  int get _rank => 0;

  @override
  StockLevel _applyTo(StockLevel level) => level.moved(
    physical: _unlessCounted(level, -delivered),
    reserved: quantity - delivered,
  );
}

/// Une remise ultérieure : l'article sort du rayon et du réservé.
final class PendingDelivery extends PendingStockFact {
  final int quantity;

  const PendingDelivery(super.key, super.atMs, this.quantity);

  @override
  int get _rank => 0;

  @override
  StockLevel _applyTo(StockLevel level) => level.moved(
    physical: _unlessCounted(level, -quantity),
    reserved: -quantity,
  );
}

final class PendingReception extends PendingStockFact {
  final int quantity;

  const PendingReception(super.key, super.atMs, this.quantity);

  @override
  int get _rank => 1;

  @override
  bool get _opens => true;

  @override
  StockLevel _applyTo(StockLevel level) =>
      level.moved(physical: _unlessCounted(level, quantity), opened: true);
}

/// Un comptage, de départ ou d'inventaire : il remplace le stock en rayon,
/// sauf si un comptage plus récent est déjà connu.
final class PendingCount extends PendingStockFact {
  final int counted;

  const PendingCount(super.key, super.atMs, this.counted);

  @override
  int get _rank => 2;

  @override
  bool get _opens => true;

  @override
  StockLevel _applyTo(StockLevel level) {
    final known = DateTime.tryParse(level.countedAt ?? '');
    if (known != null && known.millisecondsSinceEpoch > atMs) return level;
    return level.counted(
      counted,
      DateTime.fromMillisecondsSinceEpoch(atMs, isUtc: true).toIso8601String(),
    );
  }
}

/// Les niveaux du serveur, rejoués avec ce qui attend encore dans la file.
Map<StockKey, StockLevel> replayPendingStock(
  Map<StockKey, StockLevel> server,
  List<PendingStockFact> facts,
) {
  if (facts.isEmpty) return server;
  final ordered = [for (var i = 0; i < facts.length; i++) (i, facts[i])]
    ..sort((a, b) {
      final byTime = a.$2.atMs.compareTo(b.$2.atMs);
      if (byTime != 0) return byTime;
      final byRank = a.$2._rank.compareTo(b.$2._rank);
      return byRank != 0 ? byRank : a.$1.compareTo(b.$1);
    });
  final levels = Map.of(server);
  final opened = {
    for (final level in server.values)
      if (level.opened) level.productId,
  };
  for (final (_, fact) in ordered) {
    final (productId, size) = fact.key;
    if (fact._opens) opened.add(productId);
    // Une vente d'avant l'ouverture n'a aucun effet : elle ne sera pas comptée.
    if (!opened.contains(productId)) continue;
    final known =
        levels[fact.key] ??
        StockLevel(productId: productId, size: size, opened: true);
    levels[fact.key] = fact._applyTo(known);
  }
  return levels;
}
