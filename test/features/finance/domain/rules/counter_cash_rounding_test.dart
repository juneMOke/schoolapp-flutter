import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_cash_rounding.dart';

int fc(int francs) => francs * 100;

void main() {
  group('nearestCdfStep — 500 FC le plus proche, égalité vers le haut', () {
    final cases = <int, int>{
      94050: 94000,
      94450: 94500,
      94250: 94500,
      94249: 94000,
      228000: 228000,
      0: 0,
      249: 0,
      250: 500,
    };
    cases.forEach((exact, expected) {
      test('$exact FC → $expected FC', () {
        expect(CounterCashRounding.nearestCdfStep(fc(exact)), fc(expected));
      });
    });

    test('les centimes comptent : 94 249,99 FC → 94 000 FC', () {
      expect(CounterCashRounding.nearestCdfStep(9424999), fc(94000));
    });
  });

  group('ceilUsdStep — dollar supérieur', () {
    final cases = <int, int>{2982: 3000, 3000: 3000, 1: 100, 0: 0, 2901: 3000};
    cases.forEach((exact, expected) {
      test('$exact c → $expected c', () {
        expect(CounterCashRounding.ceilUsdStep(exact), expected);
      });
    });
  });
}
