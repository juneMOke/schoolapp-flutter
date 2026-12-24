import 'package:equatable/equatable.dart';

/// Ce que le serveur ajoute à la fiche d'un article : le reçu par taille et
/// les ventes de l'année.
class ArticleSheet extends Equatable {
  /// Total des réceptions par taille (`null` : sans taille).
  final Map<String?, int> received;
  final int soldUnits;
  final int saleCount;

  const ArticleSheet({
    required this.received,
    required this.soldUnits,
    required this.saleCount,
  });

  @override
  List<Object?> get props => [received, soldUnits, saleCount];
}
