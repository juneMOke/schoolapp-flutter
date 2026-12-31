import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_arrears_plan.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_checks.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_salaries_plan.dart';

import 'payment_builders.dart';

const _choices = PayrollSalariesChoices(
  month: aug,
  currency: 'USD',
  sharePercent: 60,
  roundingStepInCents: 100,
);

void main() {
  group('salaires', () {
    final ledger = PayrollPaymentLedger(
      snapshotOf(
        nets: const {'m-1': 10050, 'm-2': 5000},
        disbursements: [paidOut('m-2', 5000)],
      ),
      PayrollPaymentBook.empty,
    );

    test('net dû − à verser = devient arriéré, agent soldé hors du compte', () {
      final plan = PayrollSalariesPlan.of(ledger, _choices);
      expect(plan.dueInCents, 10050);
      expect(plan.amountInCents, 6000);
      expect(plan.leftInCents, 4050);
      expect(plan.rows.last.isSettled, isTrue);
      expect(plan.draft.lines, hasLength(1));
      expect(plan.draft.lines.single.items.single.dueInCents, 10050);
    });

    test('un montant saisi ne dépasse jamais le dû, et se retire', () {
      final row = PayrollSalariesPlan.of(ledger, _choices).rows.first;
      final typed = _choices.adjust(row, 999999);
      expect(PayrollSalariesPlan.of(ledger, typed).amountInCents, 10050);
      expect(PayrollSalariesPlan.of(ledger, typed).adjustedCount, 1);
      final back = typed.adjust(row, null);
      expect(PayrollSalariesPlan.of(ledger, back).amountInCents, 6000);
    });

    test('ajuster au disponible baisse la part, jamais sous 1 %', () {
      final fitted = PayrollSalariesPlan.fitted(ledger, _choices, 3000);
      expect(fitted!.choices.sharePercent, lessThan(60));
      expect(fitted.needs[PayoutMode.cash], lessThanOrEqualTo(3000));
      expect(PayrollSalariesPlan.fitted(ledger, _choices, 50), isNull);
    });

    test('le brouillon ne se réserve pas à lui-même', () {
      final payment = paymentOf(
        'p-1',
        status: PayrollPaymentStatus.submitted,
        amounts: const {'m-1': (10050, 6000, 0)},
        share: 60,
      );
      final book = PayrollPaymentLedger(
        ledger.snapshot,
        PayrollPaymentBook(payments: [payment]),
      );
      final own = PayrollSalariesPlan.of(
        book,
        PayrollSalariesChoices.of(payment),
      );
      expect(own.rows.first.dueInCents, 10050);
      expect(
        PayrollSalariesPlan.of(book, _choices).rows.first.dueInCents,
        4050,
      );
    });

    test('le mois payé reste montré, et ne se paie plus', () {
      final months = PayrollSalariesPlan.months(
        PayrollPaymentLedger(
          snapshotOf(
            nets: const {'m-1': 5000},
            disbursements: [paidOut('m-1', 5000)],
          ),
          PayrollPaymentBook.empty,
        ),
        currentMonth: '2026-09',
      );
      final month = months.singleWhere((m) => m.month == aug);
      expect(month.state, PayrollPayableState.paid);
      expect(month.canPay, isFalse);
      expect(month.progress, 1);
    });
  });

  group('arriérés', () {
    final snapshot = snapshotOf(
      months: const {
        '2026-06': PayrollStatus.validated,
        '2026-07': PayrollStatus.validated,
      },
      nets: const {'m-1': 10000},
      disbursements: [paidOut('m-1', 7000, month: '2026-06')],
    );
    const manual = ManualArrear(
      id: 'arr-1',
      nature: ManualArrearNature.openingBalance,
      originMonth: '2025-09',
      currency: 'USD',
      amountPerStaffInCents: 2000,
      staffMemberIds: ['m-1'],
      serverStatus: ManualArrearStatus.approved,
      clientUpdatedAt: '2026-08-01T08:00:00Z',
    );
    final ledger = PayrollPaymentLedger(
      snapshot,
      const PayrollPaymentBook(manualArrears: [manual]),
    );

    PayrollArrearsPlan plan(PayrollArrearsChoices choices) =>
        PayrollArrearsPlan.of(ledger, choices, currentMonth: '2026-09');

    test('le montant se répartit du plus ancien au plus récent', () {
      final paid = plan(
        const PayrollArrearsChoices(currency: 'USD', amounts: {'m-1': 6000}),
      );
      expect(paid.debtInCents, 15000);
      expect(paid.leftInCents, 9000);
      expect(
        [
          for (final item in paid.draft.lines.single.items)
            (item.key, item.amountInCents),
        ],
        [('arr-1', 2000), ('2026-06', 3000), ('2026-07', 1000)],
      );
      expect(PayrollPaymentChecks(ledger).contentFailure(paid.draft), isNull);
    });

    test('décocher laisse tout dû', () {
      final none = plan(
        const PayrollArrearsChoices(currency: 'USD', selection: {}),
      );
      expect(none.amountInCents, 0);
      expect(none.leftInCents, 15000);
      expect(none.draft.lines, isEmpty);
    });

    test('seules les devises dues se proposent', () {
      expect(PayrollArrearsPlan.currencies(ledger, currentMonth: '2026-09'), [
        'USD',
      ]);
    });
  });
}
