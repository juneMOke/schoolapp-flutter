import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_agent_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payout_plan.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';

import 'payment_builders.dart';

const _cash = PayrollPayoutRow(
  staffMemberId: 'm-1',
  amountInCents: 10000,
  mode: PayoutMode.cash,
);
const _mobile = PayrollPayoutRow(
  staffMemberId: 'm-2',
  amountInCents: 5000,
  mode: PayoutMode.mobileMoney,
  operator: MobileMoneyOperator.airtelMoney,
  phone: '+243991234567',
);

void main() {
  const plan = PayrollPayoutPlan(rows: [_cash, _mobile]);

  test('rien n\'est coché : rien ne part', () {
    expect(plan.canSave, isFalse);
    expect(plan.isComplete, isFalse);
    expect(plan.needs, {PayoutMode.cash: 10000, PayoutMode.mobileMoney: 5000});
  });

  test('une signature suffit en espèces, sans attendre les autres', () {
    final signed = plan.update(_cash.copyWith(checked: true));
    expect(signed.canSave, isTrue);
    expect(signed.checkedInCents, 10000);
    expect(signed.isComplete, isFalse);
    expect(signed.payoutOf(signed.rows.first, batchId: 'b').batchId, isNull);
  });

  test('la référence commune vaut pour tous, ou chacun la sienne', () {
    final paid = plan.update(_mobile.copyWith(checked: true));
    expect(paid.blocker, PayrollPaymentRule.invalidReference);
    final common = paid.withCommon(PayoutMode.mobileMoney, 'MP240905');
    expect(common.canSave, isTrue);
    expect(common.payoutOf(common.rows.last).reference, 'MP240905');
    final each = common.withCommon(PayoutMode.mobileMoney, null);
    expect(each.blocker, PayrollPaymentRule.invalidReference);
    final own = each.update(
      _mobile.copyWith(checked: true, reference: 'MP777777'),
    );
    expect(own.canSave, isTrue);
  });

  test('« tous payés » ne coche pas qui n\'a pas ses coordonnées', () {
    final all = PayrollPayoutPlan(
      rows: [
        _mobile,
        _mobile.copyWith(phone: ''),
      ],
    ).checkAll(PayoutMode.mobileMoney, true);
    expect(all.checked, hasLength(1));
  });

  test('la situation du mois compte ce qui est versé hors du paiement', () {
    final payment = paymentOf(
      'p-1',
      status: PayrollPaymentStatus.paid,
      amounts: const {'m-1': (7000, 4000, 4000)},
    );
    final ledger = PayrollPaymentLedger(
      snapshotOf(
        disbursements: [
          paidOut('m-1', 3000),
          paidOut('m-1', 4000, paymentId: 'p-1', at: '2026-09-05T10:00:00Z'),
        ],
      ),
      PayrollPaymentBook(payments: [payment]),
    );
    final entry = PayrollPaymentEntry.of(payment, ledger);
    final agent = PayrollAgentPayment.of(entry, entry.lines.single, ledger);
    expect(agent.netInCents, 10000);
    expect(agent.paidElsewhereInCents, 3000);
    expect(agent.thisInCents, 4000);
    expect(agent.leftInCents, 3000);
    expect(agent.stillDueInCents, 3000);
    expect(agent.tracking, hasLength(2));
  });
}
