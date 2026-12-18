import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/finance/cashier/data/collect/counter_collect_recorder.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/record_counter_payment_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/record_payment_use_case.dart';

class _Repo extends Mock implements FinanceOfflineRepository {}

const rate = 2850 * 1000000;

CollectLine line(
  String id,
  int remaining,
  String currency, {
  String? payIn,
  int? typed,
  CollectDriver driver = CollectDriver.value,
}) {
  final i = AccountInstallment(
    chargeId: id,
    rank: 1,
    label: 'T1',
    expectedCents: remaining,
    paidCents: 0,
    currency: currency,
    dueAt: '2026-09-01',
  );
  return CollectLine(
    fee: AccountFee(
      key: id,
      name: 'Frais $id',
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

CollectCash preview(List<CollectLine> lines) {
  final recorder = CounterCollectRecorder(
    RecordCounterPaymentUseCase(RecordPaymentUseCase(_Repo())),
    now: () => DateTime.utc(2026, 9, 5, 10),
  );
  return recorder
      .preview(
        studentId: 's1',
        academicYearId: 'ay',
        plan: CollectPlan.of(lines, rate),
      )
      .fold((f) => throw StateError('$f'), (c) => c);
}

void main() {
  test('maquette 17 : 228 000 FC et 40 \$, sans rendu', () {
    final cash = preview([
      line('c2', 8000, 'USD', payIn: 'CDF'),
      line('c5', 4000, 'USD'),
    ]);
    expect(cash.collected.amountIn('CDF')?.amountInCents, 22800000);
    expect(cash.collected.amountIn('USD')?.amountInCents, 4000);
    expect(cash.changeGiven, isNull);
  });

  test('B : 85 000 FC réglés en dollars, 30 \$ et 500 FC rendus', () {
    final cash = preview([line('c1', 8500000, 'CDF', payIn: 'USD')]);
    expect(cash.collected.amountIn('USD')?.amountInCents, 3000);
    expect(cash.changeGiven?.amountInCents, 50000);
  });

  test('A bis : 100 000 FC donnés sur 240 \$, perçu tel quel', () {
    final cash = preview([
      line(
        'c3',
        24000,
        'USD',
        payIn: 'CDF',
        typed: 10000000,
        driver: CollectDriver.given,
      ),
    ]);
    expect(cash.collected.amountIn('CDF')?.amountInCents, 10000000);
  });

  test('deux frais en \$ payés en FC : un seul arrondi sur le total', () {
    final cash = preview([
      line('a', 3300, 'USD', payIn: 'CDF'),
      line('b', 3300, 'USD', payIn: 'CDF'),
    ]);
    // 66 \$ × 2 850 = 188 100 → 188 000 (et non 2 × 94 000 = 188 000 ici).
    expect(cash.collected.amountIn('CDF')?.amountInCents, 18800000);
  });

  test('B bis : 20 \$ donnés sur 85 000 FC, acompte de 57 000 FC', () {
    final lines = [
      line(
        'c1',
        8500000,
        'CDF',
        payIn: 'USD',
        typed: 2000,
        driver: CollectDriver.given,
      ),
    ];
    final cash = preview(lines);
    expect(cash.collected.amountIn('USD')?.amountInCents, 2000);
    expect(cash.changeGiven, isNull);
    // 20 \$ au taux 2 850 : 57 000 FC imputés, la tranche reste ouverte.
    final o = CollectPlan.of(lines, rate).outcomes.single;
    expect(o.allocationCents, 5700000);
    expect(o.settles, isFalse);
  });

  test('B bis : des dollars qui couvrent tout le reste, c’est B', () {
    final cash = preview([
      line(
        'c1',
        8500000,
        'CDF',
        payIn: 'USD',
        typed: 5000,
        driver: CollectDriver.given,
      ),
    ]);
    // Le dollar entier de B (30 \$), 500 FC rendus ; les 20 \$ de trop
    // repartent sur place, hors du versement.
    expect(cash.collected.amountIn('USD')?.amountInCents, 3000);
    expect(cash.changeGiven?.amountInCents, 50000);
  });

  test(
    'B bis : entre le reste exact et le dollar entier, ni l’un ni l’autre',
    () {
      // 29,85 \$ valent 85 052,5 FC : plus que les 85 000 FC dus, moins que les
      // 30 \$ de B. Le serveur refuserait ; la ligne ne compte pas.
      final lines = [
        line(
          'c1',
          8500000,
          'CDF',
          payIn: 'USD',
          typed: 2985,
          driver: CollectDriver.given,
        ),
      ];
      expect(CollectPlan.of(lines, rate).outcomes, isEmpty);
      // 29,83 \$ : l'écart tient dans la tolérance, l'acompte solde la tranche.
      final ok = CollectPlan.of([
        line(
          'c1',
          8500000,
          'CDF',
          payIn: 'USD',
          typed: 2983,
          driver: CollectDriver.given,
        ),
      ], rate);
      expect(ok.outcomes.single.allocationCents, 8500000);
      expect(ok.outcomes.single.receivedCents, 2983);
      expect(ok.outcomes.single.changeCdfCents, 0);
      // Le planificateur et le rapprochement du serveur l'acceptent aussi.
      final cash = preview([
        line(
          'c1',
          8500000,
          'CDF',
          payIn: 'USD',
          typed: 2983,
          driver: CollectDriver.given,
        ),
      ]);
      expect(cash.collected.amountIn('USD')?.amountInCents, 2983);
      expect(cash.changeGiven, isNull);
    },
  );
}
