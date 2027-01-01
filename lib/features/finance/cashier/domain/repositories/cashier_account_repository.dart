import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';

/// Le compte d'un élève, lu sur la tablette (R4).
abstract class CashierAccountRepository {
  Future<Either<Failure, CashierAccount>> load(
    String studentId,
    String academicYearId,
  );

  /// La série des taux de l'école (« taux du jour », pourcentage payé).
  Future<List<ExchangeRate>> rates();
}
