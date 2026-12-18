import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';

const rate = 2850 * 1000000;

CollectLine line(
  int expected,
  String currency, {
  int paid = 0,
  String? payIn,
  int? typed,
  CollectDriver driver = CollectDriver.value,
}) {
  final i = AccountInstallment(
    chargeId: 'c$expected$currency',
    rank: 1,
    label: 'T1',
    expectedCents: expected,
    paidCents: paid,
    currency: currency,
    dueAt: '2026-09-01',
  );
  return CollectLine(
    fee: AccountFee(
      key: 'f',
      name: 'Frais',
      feeCode: 'TUITION',
      currency: currency,
      installments: [i],
    ),
    installment: i,
    due: true,
    checked: true,
    payIn: payIn ?? currency,
    typedCents: typed,
    driver: driver,
  );
}

void main() {
  test('maquette 16 : 80 \$ + 40 \$ payés en dollars, 120 \$ à recevoir', () {
    final p = CollectPlan.of([line(8000, 'USD'), line(4000, 'USD')], rate);
    expect(p.toReceive.amountIn('USD')?.amountInCents, 12000);
    expect(p.toReceive.amountIn('CDF'), isNull);
    expect(p.outcomes.every((o) => o.settles), isTrue);
  });

  test('maquette 17 : 80 \$ payés en francs, 228 000 FC sans arrondi', () {
    final p = CollectPlan.of([
      line(8000, 'USD', payIn: 'CDF'),
      line(4000, 'USD'),
    ], rate);
    expect(p.toReceive.amountIn('CDF')?.amountInCents, 22800000);
    expect(p.toReceive.amountIn('USD')?.amountInCents, 4000);
    expect(p.outcomes.first.roundingCdfCents, 0);
  });

  test('A : 33 \$ en francs, 94 000 FC, arrondi −50 FC', () {
    final o = CollectPlan.of([
      line(3300, 'USD', payIn: 'CDF'),
    ], rate).outcomes.single;
    expect(o.receivedCents, 9400000);
    expect(o.roundingCdfCents, -5000);
    expect(o.rateMicros, rate);
  });

  test('A bis : acompte de 100 000 FC sur 240 \$', () {
    final o = CollectPlan.of([
      line(
        24000,
        'USD',
        payIn: 'CDF',
        typed: 10000000,
        driver: CollectDriver.given,
      ),
    ], rate).outcomes.single;
    expect(o.allocationCents, 3509);
    expect(o.receivedCents, 10000000);
    expect(o.settles, isFalse);
  });

  test('B : 85 000 FC payés en dollars, 30 \$ et 500 FC rendus', () {
    final p = CollectPlan.of([line(8500000, 'CDF', payIn: 'USD')], rate);
    final o = p.outcomes.single;
    expect(o.receivedCents, 3000);
    expect(p.changeCdfCents, 50000);
    expect(o.rateText, '0.000350877193');
  });

  test('A1 : jamais plus que le reste ; un montant partiel est un acompte', () {
    final over = CollectPlan.of([line(8000, 'USD', typed: 9000)], rate);
    expect(over.outcomes.single.allocationCents, 8000);
    final part = CollectPlan.of([line(8000, 'USD', typed: 3000)], rate);
    expect(part.outcomes.single.settles, isFalse);
  });

  test('sans taux, une ligne convertie ne compte pas', () {
    expect(
      CollectPlan.of([line(8000, 'USD', payIn: 'CDF')], null).isEmpty,
      isTrue,
    );
  });
}
