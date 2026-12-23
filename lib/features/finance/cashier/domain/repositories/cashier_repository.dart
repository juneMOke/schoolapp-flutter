import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';

/// Ce que l'Encaissement v2 lit sur la tablette à son ouverture.
class CashierSnapshot {
  final List<CashierStudent> students;

  /// « Encaissé aujourd'hui » à ce guichet : nombre de reçus, montants.
  final int receiptsToday;
  final MoneyBag collectedToday;

  const CashierSnapshot({
    required this.students,
    required this.receiptsToday,
    required this.collectedToday,
  });
}

abstract class CashierRepository {
  /// [schoolToday] : le jour de l'école (minuit, champs de Kinshasa).
  Future<Either<Failure, CashierSnapshot>> load(
    String academicYearId, {
    required DateTime schoolToday,
  });
}
