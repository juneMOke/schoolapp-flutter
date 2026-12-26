import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';

/// Dépenses ▸ Tableau de bord v2, sous `expense.read`.
abstract class ExpenseOverviewRepository {
  /// Les chiffres de la période. Sans réseau : la dernière réponse à cette
  /// **même** question, datée de son calcul ; aucune autre ne la remplace.
  Future<Either<Failure, ExpenseOverview>> overview(
    ExpenseRegisterPeriod period, {
    required DateTime today,
  });
}
