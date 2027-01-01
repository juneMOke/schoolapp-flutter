import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settlement.dart';

/// De l'argent reçu par un agent.
class PayrollReceivedPayment extends Equatable {
  /// Instant UTC ISO-8601.
  final String paidAt;

  /// `YYYY-MM` : le mois payé, ou la période d'un arriéré créé à la main.
  final String month;
  final String currency;
  final int amountInCents;

  /// Un arriéré, plutôt que le salaire du mois.
  final bool isArrears;

  /// Un arriéré créé à la main : il n'éteint aucun mois de paie.
  final bool isManual;

  const PayrollReceivedPayment({
    required this.paidAt,
    required this.month,
    required this.currency,
    required this.amountInCents,
    required this.isArrears,
    this.isManual = false,
  });

  @override
  List<Object?> get props => [
    paidAt,
    month,
    currency,
    amountInCents,
    isArrears,
    isManual,
  ];
}

/// Le compte d'un agent, dans la liste des dossiers. Les montants sont par
/// devise, jamais additionnés.
class PayrollStaffAccount extends Equatable {
  final String staffMemberId;
  final Map<String, int> receivedByCurrency;
  final Map<String, int> owedByCurrency;

  /// Les prêts décaissés pas encore remboursés.
  final Map<String, int> loansByCurrency;

  /// Sa ligne dans la paie du mois en cours ; `null` : il n'y est plus.
  final PayrollLine? currentLine;

  /// Ce qui reste à lui payer sur ce mois, validé ou prévu.
  final int currentLeftInCents;
  final PayrollReceivedPayment? lastPayment;

  const PayrollStaffAccount({
    required this.staffMemberId,
    required this.receivedByCurrency,
    required this.owedByCurrency,
    required this.loansByCurrency,
    required this.currentLine,
    required this.currentLeftInCents,
    required this.lastPayment,
  });

  bool get isOwed => owedByCurrency.isNotEmpty;

  bool get hasLoans => loansByCurrency.isNotEmpty;

  @override
  List<Object?> get props => [
    staffMemberId,
    receivedByCurrency,
    owedByCurrency,
    loansByCurrency,
    currentLine,
    currentLeftInCents,
    lastPayment,
  ];
}

/// Un mois de l'état du compte.
class PayrollStatementRow extends Equatable {
  final PayrollAgentMonth month;
  final int receivedInCents;
  final int leftInCents;

  /// `null` tant que le mois n'est pas verrouillé.
  final PayrollSettlementStatus? standing;
  final List<PayrollReceivedPayment> payments;

  /// Ce que l'école devait en tout à la fin de ce mois, dans sa devise ;
  /// `null` pour un mois pas encore verrouillé, qui n'y compte pas.
  final int? cumulatedInCents;

  const PayrollStatementRow({
    required this.month,
    required this.receivedInCents,
    required this.leftInCents,
    required this.standing,
    required this.payments,
    required this.cumulatedInCents,
  });

  String get currency => month.line.currency;

  int get dueInCents => month.line.netInCents;

  @override
  List<Object?> get props => [
    month,
    receivedInCents,
    leftInCents,
    standing,
    payments,
    cumulatedInCents,
  ];
}
