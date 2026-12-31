import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';

/// Les quatre étapes du mois, datées par le serveur ; `null` tant que l'étape
/// n'est pas franchie. Instants ISO.
class PayrollDashboardCircuit extends Equatable {
  final String? attendanceClosedAt;
  final String? submittedAt;
  final String? validatedAt;

  /// Le dernier versement, une fois tout le net versé.
  final String? settledAt;

  const PayrollDashboardCircuit({
    this.attendanceClosedAt,
    this.submittedAt,
    this.validatedAt,
    this.settledAt,
  });

  @override
  List<Object?> get props => [
    attendanceClosedAt,
    submittedAt,
    validatedAt,
    settledAt,
  ];
}

/// Les paiements de salaires du mois, dans une devise et un état.
class PayrollDashboardPayments extends Equatable {
  final String currency;
  final PayrollPaymentStatus status;
  final int count;
  final int amountInCents;
  final int paidInCents;

  const PayrollDashboardPayments({
    required this.currency,
    required this.status,
    required this.count,
    required this.amountInCents,
    required this.paidInCents,
  });

  @override
  List<Object?> get props => [
    currency,
    status,
    count,
    amountInCents,
    paidInCents,
  ];
}

/// Un agent dont les retenues dépassent le brut : son net reste à 0, et
/// [excessInCents] est ce que le brut n'a pas pu couvrir.
class PayrollDashboardOverDeducted extends Equatable {
  final String staffMemberId;
  final String fullName;
  final String currency;
  final int excessInCents;

  const PayrollDashboardOverDeducted({
    required this.staffMemberId,
    required this.fullName,
    required this.currency,
    required this.excessInCents,
  });

  @override
  List<Object?> get props => [staffMemberId, fullName, currency, excessInCents];
}
