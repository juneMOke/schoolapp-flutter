import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';

/// Le panier en cours, gardé sur l'appareil jusqu'à l'encaissement (Q2).
///
/// Jamais une erreur : un panier illisible est un panier vide.
abstract interface class BoutiqueCartStore {
  /// Le panier rangé pour cette année, ses articles relus dans [articles] : le
  /// prix vient toujours du catalogue courant. Un article qui n'y est plus
  /// n'est pas repris.
  Future<BoutiqueCart> read({
    required String academicYearId,
    required List<BoutiqueArticle> articles,
  });

  Future<void> write(BoutiqueCart cart, {required String academicYearId});
}
