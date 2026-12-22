import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';

/// La fiche d'un reçu composée depuis un versement du compte (tablette) :
/// l'œil d'un paiement, et le reçu qui s'ouvre après un encaissement (R10).
/// Les devises reçues en tête ; les parts, chacune dans la devise de son
/// frais, suivent.
ReceiptSheetModel receiptFromAccountPayment(
  CashierAccount account,
  AccountPayment payment,
  String? academicYearId,
) {
  final s = account.student;
  final received = payment.amounts.entries.toList();
  return ReceiptSheetModel(
    paymentId: payment.id,
    receiptNumber: payment.receiptNumber,
    amount: received.first,
    otherAmounts: received.skip(1).toList(),
    paidAt: payment.paidAt,
    method: payment.mobileMoney
        ? ReceiptMethod.mobileMoney
        : payment.otherMethod
        ? ReceiptMethod.other
        : ReceiptMethod.cash,
    operator: switch (payment.operator) {
      MobileMoneyOperator.mpesa => ReceiptOperator.mpesa,
      MobileMoneyOperator.orangeMoney => ReceiptOperator.orangeMoney,
      MobileMoneyOperator.airtelMoney => ReceiptOperator.airtelMoney,
      null => null,
    },
    externalReference: payment.externalReference,
    changeGiven: payment.changeGiven,
    convertedFrom: payment.convertedFrom,
    rate: payment.rate,
    cancellation: payment.cancelled
        ? ReceiptCancellation(
            at: payment.cancelledAt,
            by: payment.cancelledByName,
            reasonCode: payment.cancellationReasonCode,
            reason: payment.cancellationReason,
          )
        : null,
    collectedBy: payment.collectedByName,
    payerName: payment.payerName,
    studentName: PersonNameFormat.full(
      lastName: s.lastName,
      surname: s.surname,
      firstName: s.firstName,
    ),
    studentId: s.studentId,
    academicYearId: academicYearId,
    firstName: s.firstName,
    lastName: s.lastName,
    surname: s.surname,
    classroom: s.levelName,
    allocations: [
      for (final a in payment.allocations)
        if (a.amount case final amount?)
          ReceiptAllocation(
            label: a.feeName,
            amount: amount,
            settled: a.settled,
            total: a.total,
          ),
    ],
  );
}
