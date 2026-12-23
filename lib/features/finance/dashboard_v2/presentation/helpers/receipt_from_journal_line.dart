import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';

/// La fiche d'un reçu composée depuis une ligne du journal (photo serveur).
///
/// Le rendu de monnaie est celui du **versement**, et le serveur ne le porte
/// que sur sa première ligne (avenant C12) : ouverte depuis une autre ligne,
/// la fiche le reprend d'une ligne sœur déjà lue ([siblings], même
/// `paymentId`). Rien n'est additionné : un seul rendu par versement.
ReceiptSheetModel receiptFromJournalLine(
  FinJournalLine line, {
  Iterable<FinJournalLine> siblings = const [],
}) {
  final c = line.cancellation;
  var change = line.changeGiven;
  if (change.isEmpty) {
    for (final s in siblings) {
      if (s.paymentId == line.paymentId && s.changeGiven.isNotEmpty) {
        change = s.changeGiven;
        break;
      }
    }
  }
  return ReceiptSheetModel(
    paymentId: line.paymentId,
    receiptNumber: line.receiptNumber,
    amount: line.amount,
    paidAt: line.paidAt,
    method: switch (line.method) {
      FinPaymentMethod.cash => ReceiptMethod.cash,
      FinPaymentMethod.mobileMoney => ReceiptMethod.mobileMoney,
      FinPaymentMethod.other => ReceiptMethod.other,
    },
    operator: switch (line.mobileMoneyOperator) {
      FinMobileMoneyOperator.mpesa => ReceiptOperator.mpesa,
      FinMobileMoneyOperator.orangeMoney => ReceiptOperator.orangeMoney,
      FinMobileMoneyOperator.airtelMoney => ReceiptOperator.airtelMoney,
      null => null,
    },
    externalReference: line.externalReference,
    payerPhone: line.payerPhone,
    collectedBy: line.collectedBy,
    payerName: line.payerName,
    studentName: line.displayName,
    studentId: line.studentId,
    academicYearId: line.academicYearId,
    firstName: line.firstName,
    lastName: line.lastName,
    surname: line.surname,
    classroom: line.classroom,
    levelGroup: line.levelGroup,
    convertedFrom: line.isConverted ? line.settledCurrency : null,
    rate: line.isConverted ? line.rate : null,
    changeGiven: [
      for (final m in change)
        if (m.amountInCents > 0) m,
    ],
    // Le serveur ne sert au journal que les parts du guichet : ni report ni
    // remboursement (avenant A7). Chaque part est dans la devise du frais.
    allocations: [
      for (final f in line.feeItems)
        ReceiptAllocation(
          label: f.name ?? '',
          amount: Money(f.amountInCents, line.feeCurrency),
          settled: switch (f.statusAfter) {
            FinFeeStatusAfter.paid => true,
            FinFeeStatusAfter.partial => false,
            FinFeeStatusAfter.unknown => null,
          },
          total: f.chargeTotal,
        ),
    ],
    cancellation: c == null
        ? null
        : ReceiptCancellation(
            at: c.at,
            by: c.by,
            reasonCode: c.reasonCode,
            reason: c.reason,
          ),
  );
}
