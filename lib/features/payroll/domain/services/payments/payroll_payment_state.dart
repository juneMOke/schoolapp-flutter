import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_gesture.dart';

/// L'état à montrer : celui du serveur, avancé par les gestes de la tablette
/// encore en file.
///
/// Seuls avancent les gestes permis hors ligne (soumettre, corriger,
/// supprimer, déclarer un mois déjà verrouillé). Une décision de la direction
/// attend son accusé : on ne paie jamais sur une approbation que le serveur
/// n'a pas confirmée. Un geste refusé n'avance plus rien : le paiement revient
/// de lui-même à son état d'avant.
abstract final class PayrollPaymentState {
  static ({PayrollPaymentStatus status, bool isDeleted}) resolve(
    PayrollPaymentStatus server,
    Iterable<PayrollPaymentGesture> gestures,
  ) {
    var status = server;
    var deleted = false;
    for (final gesture in gestures) {
      if (!gesture.isInFlight || gesture.needsReceipt) continue;
      switch (gesture.kind) {
        case PayrollPaymentGestureKind.submit
            when status == PayrollPaymentStatus.draft:
          status = PayrollPaymentStatus.submitted;
        case PayrollPaymentGestureKind.correct
            when status == PayrollPaymentStatus.rejected:
          status = PayrollPaymentStatus.draft;
        case PayrollPaymentGestureKind.declare
            when status == PayrollPaymentStatus.draft:
          status = PayrollPaymentStatus.approved;
        case PayrollPaymentGestureKind.delete:
          deleted = true;
        case _:
          break;
      }
    }
    return (status: status, isDeleted: deleted);
  }
}
