import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';

/// Ce qu'un paiement a décidé pour un agent. [submissionRank] : sa place dans
/// l'ordre des soumissions, la plus grande parlant en dernier.
typedef PayrollPaymentDecision = ({
  int submissionRank,
  PayrollPaymentStatus status,
  int dueInCents,
  int amountInCents,
});

/// Payé, différé et non payé d'une ligne figée (contrat Paie v2, §3.4) : leur
/// somme est toujours le net.
class PayrollProgress {
  final int paidInCents;
  final int deferredInCents;
  final int unpaidInCents;

  const PayrollProgress._(
    this.paidInCents,
    this.deferredInCents,
    this.unpaidInCents,
  );

  /// Le différé est ce que la dernière décision en vigueur a choisi de ne pas
  /// verser, borné au reste. Un mois sans aucun paiement ([monthHasPayment])
  /// garde le différé figé sur sa ligne.
  factory PayrollProgress.of({
    required int netInCents,
    required int paidInCents,
    required int frozenDeferredInCents,
    required bool monthHasPayment,
    required Iterable<PayrollPaymentDecision> decisions,
  }) {
    final rest = netInCents > paidInCents ? netInCents - paidInCents : 0;
    PayrollPaymentDecision? last;
    for (final decision in decisions) {
      if (!decision.status.isInForce) continue;
      if (last == null || decision.submissionRank > last.submissionRank) {
        last = decision;
      }
    }
    final decided = !monthHasPayment
        ? frozenDeferredInCents
        : last == null
        ? 0
        : last.dueInCents - last.amountInCents;
    final deferred = decided.clamp(0, rest);
    return PayrollProgress._(paidInCents, deferred, rest - deferred);
  }
}
