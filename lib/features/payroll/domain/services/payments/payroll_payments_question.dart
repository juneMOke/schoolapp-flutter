import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';

/// Les deux lectures de l'écran Paiements : par paiement, ou par agent.
enum PayrollPaymentsView { payments, agents }

/// Le filtre « Statut » (spec Paiements, R4).
enum PayrollPaymentsStatus {
  all,

  /// Brouillon, à valider ou à verser.
  ongoing,
  toApprove,
  toPay,
  paid,
}

/// Ce que l'écran demande : période, lecture, filtres et recherche.
class PayrollPaymentsQuestion extends Equatable {
  /// `YYYY-MM` ; `null` : toutes les périodes.
  final String? month;
  final PayrollPaymentsView view;

  /// `null` : salaires et arriérés.
  final PayrollPaymentKind? kind;
  final PayrollPaymentsStatus status;

  /// `null` : les deux circuits.
  final PayrollCircuitKind? circuit;

  /// Ne vaut que sous le circuit « Déclaration » ; `null` : toutes.
  final PayrollReviewStatus? review;
  final String search;

  const PayrollPaymentsQuestion({
    this.month,
    this.view = PayrollPaymentsView.payments,
    this.kind,
    this.status = PayrollPaymentsStatus.all,
    this.circuit,
    this.review,
    this.search = '',
  });

  bool get hasFilters =>
      kind != null ||
      status != PayrollPaymentsStatus.all ||
      circuit != null ||
      review != null ||
      search.trim().isNotEmpty;

  /// Les mêmes période et lecture, sans filtre.
  PayrollPaymentsQuestion get cleared =>
      PayrollPaymentsQuestion(month: month, view: view);

  PayrollPaymentsQuestion copyWith({
    String? Function()? month,
    PayrollPaymentsView? view,
    PayrollPaymentKind? Function()? kind,
    PayrollPaymentsStatus? status,
    PayrollCircuitKind? Function()? circuit,
    PayrollReviewStatus? Function()? review,
    String? search,
  }) {
    final nextCircuit = circuit == null ? this.circuit : circuit();
    return PayrollPaymentsQuestion(
      month: month == null ? this.month : month(),
      view: view ?? this.view,
      kind: kind == null ? this.kind : kind(),
      status: status ?? this.status,
      circuit: nextCircuit,
      // La vérification n'existe que sur une déclaration.
      review: nextCircuit != PayrollCircuitKind.declaration
          ? null
          : review == null
          ? this.review
          : review(),
      search: search ?? this.search,
    );
  }

  @override
  List<Object?> get props => [
    month,
    view,
    kind,
    status,
    circuit,
    review,
    search,
  ];
}
