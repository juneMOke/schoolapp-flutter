import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';

/// Une case de la grille : un article, et un niveau ou `null` (prix unique).
typedef PriceCell = (String articleId, String? levelId);

/// Un prix changé dans la grille.
class PriceChange extends Equatable {
  final PriceCell cell;

  /// Le prix que l'écran montrait ; `null` pour une case vide.
  final int? expectedInCents;
  final int priceInCents;

  const PriceChange({
    required this.cell,
    required this.expectedInCents,
    required this.priceInCents,
  });

  @override
  List<Object?> get props => [cell, expectedInCents, priceInCents];
}

/// Un autre poste a changé des cases entre-temps : rien n'est enregistré, et
/// voici leur prix actuel.
class PricesChangedFailure extends ConflictFailure {
  final Map<PriceCell, int?> current;

  const PricesChangedFailure(this.current) : super('PRICE_CHANGED');

  @override
  List<Object?> get props => [message, current];
}
