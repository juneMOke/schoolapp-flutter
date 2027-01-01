import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';

/// Les dépenses d'un jour et ce qu'en dit son en-tête (R3).
class ExpenseRegisterDay extends Equatable {
  final DateTime day;
  final List<Expense> expenses;
  final int paidCount;
  final int approvedCount;
  final int pendingCount;

  /// En centimes, par devise ; avances et dépôts exclus.
  final Map<String, ExpenseTally> disbursed;
  final Map<String, ExpenseTally> committed;

  /// Les types du jour, sans doublon, dans l'ordre des lignes.
  final List<String> typeIds;

  const ExpenseRegisterDay({
    required this.day,
    required this.expenses,
    required this.paidCount,
    required this.approvedCount,
    required this.pendingCount,
    required this.disbursed,
    required this.committed,
    required this.typeIds,
  });

  factory ExpenseRegisterDay.of(
    DateTime day,
    List<Expense> expenses, {
    required String? Function(Expense expense) typeCodeOf,
  }) {
    ExpenseTileTotals read(ExpenseTile tile) =>
        ExpenseTiles.read(tile, expenses, typeCodeOf: typeCodeOf);
    final paid = read(ExpenseTile.disbursed);
    final approved = read(ExpenseTile.toPay);
    return ExpenseRegisterDay(
      day: day,
      expenses: expenses,
      paidCount: paid.expenses.length,
      approvedCount: approved.expenses.length,
      pendingCount: read(ExpenseTile.pending).expenses.length,
      disbursed: paid.byCurrency,
      committed: approved.byCurrency,
      typeIds: {for (final e in expenses) e.typeId}.toList(),
    );
  }

  /// Rien de décaissé ni d'engagé.
  bool get hasNoAmount =>
      disbursed.values.every((t) => t.count == 0) &&
      committed.values.every((t) => t.count == 0);

  @override
  List<Object?> get props => [day, expenses];
}

/// L'état du bon de sortie se déduit de la dépense (contrat §2.1).
enum ExpenseSlipState {
  toApprove,
  toPay,
  paid,
  cancelled;

  static ExpenseSlipState of(Expense expense) {
    if (expense.isWithdrawn) return cancelled;
    return switch (expense.status) {
      ExpenseStatus.pending => toApprove,
      ExpenseStatus.approved => toPay,
      ExpenseStatus.paid => paid,
      ExpenseStatus.refused || ExpenseStatus.retracted => cancelled,
    };
  }
}
