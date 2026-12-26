import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_block.dart';

/// Un état « à ce jour », toutes dates confondues : ses montants par devise,
/// l'âge du plus ancien et combien ont sept jours ou plus.
class ExpenseOverviewWaiting extends Equatable {
  final Map<String, ExpenseStatsTally> byCurrency;
  final int? oldestDays;
  final int lateCount;

  const ExpenseOverviewWaiting({
    required this.byCurrency,
    required this.oldestDays,
    required this.lateCount,
  });

  int get count => byCurrency.values.fold(0, (sum, t) => sum + t.count);

  @override
  List<Object?> get props => [byCurrency, oldestDays, lateCount];
}

/// Les quatre états à ce jour : ils ne suivent pas la période.
class ExpenseOverviewToDate extends Equatable {
  final ExpenseOverviewWaiting toPay;
  final ExpenseOverviewWaiting pending;
  final ExpenseOverviewWaiting toVisa;
  final ExpenseOverviewWaiting flagged;

  const ExpenseOverviewToDate({
    required this.toPay,
    required this.pending,
    required this.toVisa,
    required this.flagged,
  });

  bool get isZero =>
      [toPay, pending, toVisa, flagged].every((waiting) => waiting.count == 0);

  @override
  List<Object?> get props => [toPay, pending, toVisa, flagged];
}

/// Les repères de la période. Une moyenne sans aucun cas vaut `null`.
class ExpenseOverviewBenchmarks extends Equatable {
  final int declarationCount;
  final int authorizationCount;
  final int declarationSharePercent;
  final int visaedCount;
  final double? requestToDecisionDays;
  final double? approvalToPaymentDays;

  /// La part des salaires, par devise ; `null` sans le droit de les lire.
  final Map<String, int>? salariesSharePercent;

  const ExpenseOverviewBenchmarks({
    required this.declarationCount,
    required this.authorizationCount,
    required this.declarationSharePercent,
    required this.visaedCount,
    required this.requestToDecisionDays,
    required this.approvalToPaymentDays,
    required this.salariesSharePercent,
  });

  @override
  List<Object?> get props => [
    declarationCount,
    authorizationCount,
    declarationSharePercent,
    visaedCount,
    requestToDecisionDays,
    approvalToPaymentDays,
    salariesSharePercent,
  ];
}
