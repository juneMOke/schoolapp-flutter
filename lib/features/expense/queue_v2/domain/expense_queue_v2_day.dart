import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_age.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';

/// Un jour de la file : ses lignes, son retard, sa somme par devise.
class ExpenseQueueV2Day extends Equatable {
  final DateTime day;
  final List<Expense> expenses;
  final int lateCount;

  /// En centimes, par devise ; avances et dépôts exclus.
  final Map<String, ExpenseTally> totals;
  final List<String> typeIds;

  const ExpenseQueueV2Day({
    required this.day,
    required this.expenses,
    required this.lateCount,
    required this.totals,
    required this.typeIds,
  });

  factory ExpenseQueueV2Day.of(
    DateTime day,
    List<Expense> expenses, {
    required DateTime today,
    required String? Function(Expense expense) typeCodeOf,
  }) => ExpenseQueueV2Day(
    day: day,
    expenses: expenses,
    lateCount: expenses
        .where((e) => ExpenseAge.of(e, today: today)?.isLate ?? false)
        .length,
    totals: tally(expenses, typeCodeOf),
    typeIds: {for (final e in expenses) e.typeId}.toList(),
  );

  /// Les sommes d'une liste, devise par devise, jamais additionnées.
  static Map<String, ExpenseTally> tally(
    Iterable<Expense> expenses,
    String? Function(Expense expense) typeCodeOf,
  ) {
    final sums = {
      for (final c in ExpenseTiles.currencies) c: ExpenseTally.zero,
    };
    for (final e in expenses) {
      if (ExpenseTiles.isOffExpense(typeCodeOf(e))) continue;
      sums[e.currency] = (sums[e.currency] ?? ExpenseTally.zero).plus(
        e.amountInCents,
      );
    }
    return sums;
  }

  @override
  List<Object?> get props => [day, expenses, lateCount];
}
