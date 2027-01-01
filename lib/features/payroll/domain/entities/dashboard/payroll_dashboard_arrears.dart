import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';

/// Ce qui reste dû sur la paie validée d'un mois, dans une devise.
class PayrollDashboardDue extends Equatable {
  /// `YYYY-MM`, le mois d'origine.
  final String month;
  final String currency;
  final int dueInCents;
  final bool prioritized;

  const PayrollDashboardDue({
    required this.month,
    required this.currency,
    required this.dueInCents,
    this.prioritized = false,
  });

  @override
  List<Object?> get props => [month, currency, dueInCents, prioritized];
}

/// Ce qui reste dû sur un arriéré créé à la main.
class PayrollDashboardManualDue extends Equatable {
  final String arrearId;
  final ManualArrearNature nature;

  /// `YYYY-MM`, le mois d'origine.
  final String originMonth;
  final String currency;
  final int dueInCents;

  const PayrollDashboardManualDue({
    required this.arrearId,
    required this.nature,
    required this.originMonth,
    required this.currency,
    required this.dueInCents,
  });

  @override
  List<Object?> get props => [
    arrearId,
    nature,
    originMonth,
    currency,
    dueInCents,
  ];
}

/// Les arriérés d'un agent, un par mois d'origine et par devise, du plus
/// ancien au plus récent.
class PayrollDashboardArrears extends Equatable {
  final String staffMemberId;
  final String fullName;
  final List<PayrollDashboardDue> dues;
  final List<PayrollDashboardManualDue> manualDues;

  const PayrollDashboardArrears({
    required this.staffMemberId,
    required this.fullName,
    this.dues = const [],
    this.manualDues = const [],
  });

  bool get isEmpty => dues.isEmpty && manualDues.isEmpty;

  /// Restes de paies validées et arriérés créés à la main, ensemble : la même
  /// dette que dans Arriérés, Dossiers et Paiements.
  int dueIn(String currency) =>
      dues
          .where((due) => due.currency == currency)
          .fold(0, (sum, due) => sum + due.dueInCents) +
      manualDues
          .where((due) => due.currency == currency)
          .fold(0, (sum, due) => sum + due.dueInCents);

  @override
  List<Object?> get props => [staffMemberId, fullName, dues, manualDues];
}
