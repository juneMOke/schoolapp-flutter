import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_checkout.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/recorded_sale.dart';

/// Encaissement d'une vente boutique.
abstract class BoutiqueSaleRepository {
  /// Écrit la vente en local et met son push en file. **Rend immédiatement** :
  /// le réseau n'est jamais sur le chemin du guichet.
  ///
  /// [expectedDue], [expectedFrancChangeCents] : le montant et la monnaie
  /// affichés. S'ils ne correspondent plus au calcul refait ici, la vente est
  /// refusée ([SaleAmountChangedFailure]).
  Future<Either<Failure, RecordedSale>> recordSale({
    required BoutiqueCart cart,
    required String academicYearId,
    required MoneyBag expectedDue,
    int expectedFrancChangeCents = 0,
    String? cashierName,
  });
}
