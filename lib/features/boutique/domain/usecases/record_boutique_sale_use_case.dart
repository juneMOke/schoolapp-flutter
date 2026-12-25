import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/cash_register_lock.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/recorded_sale.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_sale_repository.dart';

/// Encaisse la vente au comptant : écriture locale, push différé.
///
/// Refusée, sans rien écrire, si la caisse d'une devise posée au comptoir est
/// close aujourd'hui : [CashRegisterClosedFailure].
class RecordBoutiqueSaleUseCase {
  final BoutiqueSaleRepository _repository;
  final CashRegisterLock? _lock;

  const RecordBoutiqueSaleUseCase(this._repository, {CashRegisterLock? lock})
    : _lock = lock;

  Future<Either<Failure, RecordedSale>> call({
    required BoutiqueCart cart,
    required String academicYearId,
    required MoneyBag expectedDue,
    int expectedFrancChangeCents = 0,
    String? cashierName,
  }) async {
    final guard = await guardCashRegisters(
      _lock,
      {
        ...expectedDue.withoutZeros.currencies,
        // La monnaie sort de la caisse en francs.
        if (expectedFrancChangeCents > 0) CurrencyCode.cdf,
      }.toList(),
    );
    return guard.fold(
      (failure) async => Left(failure),
      (_) => _repository.recordSale(
        cart: cart,
        academicYearId: academicYearId,
        expectedDue: expectedDue,
        expectedFrancChangeCents: expectedFrancChangeCents,
        cashierName: cashierName,
      ),
    );
  }
}
