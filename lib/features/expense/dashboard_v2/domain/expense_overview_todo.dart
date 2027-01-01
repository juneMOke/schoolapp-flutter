import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_block.dart';

/// Les points « À traiter », dans l'ordre du contrat. Un code que cette
/// version ne connaît pas est écarté à la lecture, jamais affiché à faux.
enum ExpenseTodoCode {
  pendingLate('PENDING_LATE'),
  flagged('FLAGGED'),
  toVisa('TO_VISA'),
  approvedLate('APPROVED_LATE'),
  salariesDue('SALARIES_DUE'),
  paidWithoutFunds('PAID_WITHOUT_FUNDS'),
  selfApproved('SELF_APPROVED'),
  miscOver15('MISC_OVER_15'),
  unusualAmount('UNUSUAL_AMOUNT'),
  recurringDue('RECURRING_DUE');

  const ExpenseTodoCode(this.wire);

  final String wire;

  static ExpenseTodoCode? fromWire(String? raw) =>
      values.where((code) => code.wire == raw?.toUpperCase()).firstOrNull;
}

/// Un point : combien, pour quels montants, et les dépenses qu'il compte.
class ExpenseOverviewTodo extends Equatable {
  final ExpenseTodoCode code;
  final int count;
  final Map<String, ExpenseStatsTally> byCurrency;
  final int? oldestDays;
  final bool high;

  /// Les dépenses comptées ; `null` pour les salaires (des agents).
  final Set<String>? expenseIds;

  const ExpenseOverviewTodo({
    required this.code,
    required this.count,
    required this.byCurrency,
    required this.oldestDays,
    required this.high,
    required this.expenseIds,
  });

  @override
  List<Object?> get props => [
    code,
    count,
    byCurrency,
    oldestDays,
    high,
    expenseIds,
  ];
}
