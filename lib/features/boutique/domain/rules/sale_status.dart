/// Le statut d'une vente : calculé, jamais saisi (contrat Boutique v2 §2).
enum SaleStatus {
  cancelled('CANCELLED'),
  toDeliver('TO_DELIVER'),
  delivered('DELIVERED');

  final String wire;

  const SaleStatus(this.wire);

  static SaleStatus? fromWire(String? wire) {
    for (final status in values) {
      if (status.wire == wire) return status;
    }
    return null;
  }

  /// L'annulation l'emporte ; un seul article restant suffit à « à remettre ».
  static SaleStatus of({
    required bool cancelled,
    required Iterable<int> remaining,
  }) {
    if (cancelled) return SaleStatus.cancelled;
    return remaining.any((quantity) => quantity > 0)
        ? SaleStatus.toDeliver
        : SaleStatus.delivered;
  }
}
