import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';

/// Tout ce que la tablette sait des paiements et des arriérés créés à la main.
/// Se lit avec le `PayrollSnapshot`, qui porte les salaires et leurs
/// versements.
class PayrollPaymentBook {
  /// Le plus récent d'abord, supprimés exclus.
  final List<PayrollPayment> payments;
  final List<ManualArrear> manualArrears;
  final List<ManualArrearDisbursement> manualDisbursements;

  const PayrollPaymentBook({
    this.payments = const [],
    this.manualArrears = const [],
    this.manualDisbursements = const [],
  });

  static const PayrollPaymentBook empty = PayrollPaymentBook();

  PayrollPayment? payment(String id) =>
      payments.where((payment) => payment.id == id).firstOrNull;

  ManualArrear? manualArrear(String id) =>
      manualArrears.where((arrear) => arrear.id == id).firstOrNull;
}
