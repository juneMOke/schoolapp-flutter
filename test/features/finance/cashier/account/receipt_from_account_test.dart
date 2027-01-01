import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/receipt_from_account.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';

import 'cashier_account_harness.dart';

void main() {
  test('la fiche d’un reçu du compte : élève, reçu, parts par frais', () {
    final payment = AccountPayment(
      id: 'p9',
      receiptNumber: 'FA-2026-0855',
      paidAt: DateTime(2026, 9, 5, 18, 10),
      amounts: MoneyBag.of(const [Money(12000, 'USD')]),
      payerName: 'Banza Wembo Sarah',
      collectedByName: 'Moke Junior',
      cancelled: false,
      allocations: const [
        AccountAllocation(
          feeName: 'Frais de scolarité',
          settled: false,
          amount: Money(8000, 'USD'),
          total: Money(24000, 'USD'),
        ),
        AccountAllocation(
          feeName: 'Fournitures scolaires',
          settled: true,
          amount: Money(4000, 'USD'),
          total: Money(4000, 'USD'),
        ),
        // Une part sans montant connu n'est pas inventée.
        AccountAllocation(feeName: 'Inconnu', settled: true),
      ],
    );
    final m = receiptFromAccountPayment(josue(), payment, 'ay');
    expect(m.paymentId, 'p9');
    expect(m.receiptNumber, 'FA-2026-0855');
    expect(m.amount, const Money(12000, 'USD'));
    expect(m.method, ReceiptMethod.cash);
    expect(m.studentId, 's1');
    expect(m.academicYearId, 'ay');
    expect(m.classroom, '1ère primaire');
    expect(m.allocations.map((a) => a.label), [
      'Frais de scolarité',
      'Fournitures scolaires',
    ]);
    expect(m.allocations.first.settled, isFalse);
    expect(m.allocations.first.total, const Money(24000, 'USD'));
  });

  test('mobile money et rendu de monnaie passent sur la fiche', () {
    final payment = AccountPayment(
      id: 'p10',
      receiptNumber: 'FA-2026-0856',
      paidAt: DateTime(2026, 9, 5, 18, 20),
      amounts: MoneyBag.of(const [Money(3000, 'USD')]),
      payerName: null,
      collectedByName: null,
      cancelled: false,
      allocations: const [],
      mobileMoney: true,
      operator: MobileMoneyOperator.mpesa,
      externalReference: 'MP2609AB12',
      changeGiven: const [Money(150000, 'CDF')],
    );
    final m = receiptFromAccountPayment(josue(), payment, 'ay');
    expect(m.method, ReceiptMethod.mobileMoney);
    expect(m.operator, ReceiptOperator.mpesa);
    expect(m.externalReference, 'MP2609AB12');
    expect(m.changeGiven, const [Money(150000, 'CDF')]);
  });
}
