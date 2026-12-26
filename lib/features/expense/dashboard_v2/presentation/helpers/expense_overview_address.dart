import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_address.dart';

/// Le Tableau de bord dans l'adresse : sa période et sa lecture.
abstract final class ExpenseOverviewAddress {
  static const readingParam = 'lecture';
  static const _cumulative = 'cumul';
  static const _monthly = 'mois';

  static const keys = [
    ExpenseRegisterAddress.periodParam,
    ExpenseRegisterAddress.fromParam,
    ExpenseRegisterAddress.toParam,
    readingParam,
  ];

  static Map<String, String?> toParams(
    ExpenseRegisterPeriod period, {
    required bool cumulative,
  }) => {
    ExpenseRegisterAddress.periodParam: period.scope.name,
    ExpenseRegisterAddress.fromParam: period.range?.fromKey,
    ExpenseRegisterAddress.toParam: period.range?.toKey,
    readingParam: cumulative ? _cumulative : null,
  };

  static bool? cumulativeOf(Map<String, String?> values) =>
      switch (values[readingParam]) {
        _cumulative => true,
        _monthly => false,
        // Absente alors que l'adresse parle : la lecture par défaut.
        _ => false,
      };
}
