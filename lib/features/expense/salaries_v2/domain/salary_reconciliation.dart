import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';

import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';

/// Le rapprochement d'un mois, dans une devise (R8) :
/// brut − avances − autres retenues = net ; net − décaissé = reste.
class SalaryReconciliation {
  final SalaryOrder order;
  final String currency;
  final int grossInCents;
  final int advancesInCents;

  /// Absences, IPR, CNSS, garderie, retenues de l'école : la ligne n'est
  /// montrée que si elle n'est pas nulle.
  final int otherDeductionsInCents;
  final int netInCents;
  final int paidInCents;

  const SalaryReconciliation({
    required this.order,
    required this.currency,
    required this.grossInCents,
    required this.advancesInCents,
    required this.otherDeductionsInCents,
    required this.netInCents,
    required this.paidInCents,
  });

  bool get isValidated => order.isValidated;

  int get remainingInCents => isValidated ? netInCents - paidInCents : 0;

  /// L'égalité est fausse : à vérifier dans le Livre de paie.
  bool get hasGap =>
      grossInCents - advancesInCents - otherDeductionsInCents != netInCents;

  bool get isReconciled => isValidated && remainingInCents == 0 && !hasGap;

  /// Un relevé par devise de l'ordre. Un net nul y compte aussi : son brut et
  /// ses retenues font partie de l'égalité.
  static List<SalaryReconciliation> of(SalaryOrder order) {
    final lines = order.view.lines;
    final currencies = {for (final line in lines) line.currency}.toList()
      ..sort((a, b) => b.compareTo(a));
    return [
      for (final currency in currencies)
        () {
          final mine = lines.where((l) => l.currency == currency);
          int sum(int Function(PayrollLine) of) =>
              mine.fold(0, (total, line) => total + of(line));
          return SalaryReconciliation(
            order: order,
            currency: currency,
            grossInCents: sum((l) => l.grossInCents),
            advancesInCents: sum((l) => l.advanceInCents),
            otherDeductionsInCents: sum((l) => l.deductions.totalInCents),
            netInCents: sum((l) => l.netInCents),
            paidInCents: order.paid[currency] ?? 0,
          );
        }(),
    ];
  }
}
