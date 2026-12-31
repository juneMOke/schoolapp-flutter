import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_arrear.dart';

/// D'où vient une dette de l'école envers un agent.
enum PayrollDebtOrigin { deferred, unpaid, partial, manual }

/// Une dette rattachée à son mois d'origine : le reste d'un salaire figé
/// ([salary]) ou celui d'un arriéré créé à la main ([manual]).
class PayrollDebt extends Equatable {
  final PayrollArrear? salary;
  final ManualArrear? manual;

  /// `YYYY-MM`.
  final String month;
  final String currency;
  final int netInCents;
  final int paidInCents;
  final int dueInCents;

  /// Ce qui peut encore entrer dans un paiement (§3.1) : le dû moins ce qu'un
  /// paiement en cours réserve déjà.
  final int availableInCents;
  final PayrollDebtOrigin origin;

  /// La part que le dernier paiement a décidé de verser, en % ; `null` : aucun
  /// paiement n'a décidé, ou il versait tout.
  final int? paidSharePercent;

  const PayrollDebt({
    this.salary,
    this.manual,
    required this.month,
    required this.currency,
    required this.netInCents,
    required this.paidInCents,
    required this.dueInCents,
    required this.availableInCents,
    required this.origin,
    this.paidSharePercent,
  });

  bool get prioritized => salary?.prioritized ?? false;

  String? get reason => salary?.reason ?? manual?.reason;

  @override
  List<Object?> get props => [
    salary,
    manual,
    month,
    currency,
    netInCents,
    paidInCents,
    dueInCents,
    availableInCents,
    origin,
    paidSharePercent,
  ];
}

/// Tout ce que l'école doit à un agent, du mois le plus ancien au plus récent.
class PayrollDebtor extends Equatable {
  final String staffMemberId;
  final List<PayrollDebt> debts;

  const PayrollDebtor({required this.staffMemberId, required this.debts});

  List<String> get currencies =>
      {for (final debt in debts) debt.currency}.toList()..sort();

  int dueIn(String currency) => debts
      .where((debt) => debt.currency == currency)
      .fold(0, (sum, debt) => sum + debt.dueInCents);

  /// Rien à payer de plus : un paiement en cours réserve déjà tout.
  bool get isReserved => debts.every((debt) => debt.availableInCents <= 0);

  String get oldestMonth => debts.first.month;

  bool get prioritized => debts.any((debt) => debt.prioritized);

  /// Les salaires : eux seuls peuvent passer en priorité (U12).
  List<PayrollArrear> get salaries => [for (final debt in debts) ?debt.salary];

  /// L'origine de la dette la plus ancienne : celle que la ligne affiche.
  PayrollDebt get main => debts.first;

  @override
  List<Object?> get props => [staffMemberId, debts];
}
