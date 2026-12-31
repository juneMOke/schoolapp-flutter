import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_debt.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_debt_register.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';

import '../../presentation/v2/payroll_v2_fixtures.dart';

void main() {
  PayrollDebtRegister register({
    PayrollPaymentBook? book,
    String currentMonth = '2026-09',
  }) => PayrollDebtRegister.of(
    PayrollPaymentLedger(
      PayrollV2School.snapshot(),
      book ?? PayrollV2School.book(),
    ),
    currentMonth: currentMonth,
  );

  int origins(PayrollDebtRegister r) => [
    for (final origin in PayrollDebtOrigin.values)
      r.sumIn('USD', origins: {origin}),
  ].fold(0, (a, b) => a + b);

  test('la dette est la somme des origines, arriérés à la main compris', () {
    final r = register();
    expect(r.currentMonthDue, isEmpty);
    expect(origins(r), r.totalIn('USD'));
    expect(r.sumIn('USD', origins: {PayrollDebtOrigin.manual}), 12000);
    expect(
      r.ledger.dueByStaff('USD').values.fold(0, (a, b) => a + b),
      r.totalIn('USD'),
    );
  });

  test('le mois en cours n est un arriéré que pour sa part différée', () {
    // En août même : le reste différé par le paiement est un arriéré ; celui
    // de BOKELE, hors du paiement, se verse dans Paiements.
    final r = register(currentMonth: '2026-08');
    expect(r.currentMonthDue, {'USD': 22595});
    expect(origins(r) + 22595, r.totalIn('USD'));
    expect(r.debtor('m-9'), isNull);
  });

  test('du plus ancien au plus récent, l origine lue dans les paiements', () {
    final r = register();
    expect(r.debtors.first.staffMemberId, 'm-2');
    final nsimba = r.debtor('M-1')!;
    expect(nsimba.debts.map((d) => d.month), ['2026-07', '2026-08']);
    expect(nsimba.debts.map((d) => d.origin), [
      PayrollDebtOrigin.partial,
      PayrollDebtOrigin.deferred,
    ]);
    expect(nsimba.debts.last.paidSharePercent, 60);
  });

  test('ce qu un paiement réserve n est plus disponible, mais reste dû', () {
    final r = register(
      book: PayrollV2School.book(more: [PayrollV2School.reserving()]),
    );
    final mputu = r.debtor('m-11')!;
    expect(mputu.dueIn('USD'), 5092);
    expect(mputu.isReserved, isTrue);
  });

  test('un arriéré pas encore approuvé n est pas dû', () {
    final r = register(
      book: PayrollV2School.book(
        manual: [PayrollV2School.opening(status: ManualArrearStatus.submitted)],
      ),
    );
    expect(r.debtor('m-2'), isNull);
  });
}
