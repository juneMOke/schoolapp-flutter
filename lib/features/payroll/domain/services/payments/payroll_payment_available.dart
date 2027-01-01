import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';

/// Ce qu'un paiement a décidé pour un agent et un mois, et ce qu'il en a déjà
/// versé.
typedef PayrollReservation = ({
  PayrollPaymentStatus status,
  int amountInCents,
  int paidInCents,
});

/// Ce qui peut encore entrer dans un paiement (contrat Paie v2, §3.1) :
/// `max(0, net − versements vivants − restes réservés)`. C'est la protection
/// contre le double paiement, que le serveur rejoue sous verrou.
class PayrollAvailable {
  final int paidInCents;
  final int reservedInCents;
  final int availableInCents;

  const PayrollAvailable._(
    this.paidInCents,
    this.reservedInCents,
    this.availableInCents,
  );

  /// [liveInCents] : les versements vivants, tous paiements confondus.
  factory PayrollAvailable.of({
    required int netInCents,
    required Iterable<int> liveInCents,
    required Iterable<PayrollReservation> payments,
  }) {
    final paid = liveInCents.fold(0, (sum, amount) => sum + amount);
    final reserved = payments.fold(0, (sum, payment) {
      final left = payment.amountInCents - payment.paidInCents;
      return payment.status.reserves && left > 0 ? sum + left : sum;
    });
    final available = netInCents - paid - reserved;
    return PayrollAvailable._(paid, reserved, available < 0 ? 0 : available);
  }
}
