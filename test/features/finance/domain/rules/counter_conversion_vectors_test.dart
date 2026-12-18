import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_cash_rounding.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_conversion.dart';

/// Les vecteurs du serveur (`finance/v2/cash-conversion-vectors.json`, copiés
/// tels quels du commit back 29a888c0) : la tablette calcule au centime près
/// ce que le serveur vérifiera.
void main() {
  final vectors =
      jsonDecode(
            File(
              'test/fixtures/finance/v2/cash-conversion-vectors.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  List<Map<String, dynamic>> cases(String key) =>
      (vectors[key] as List).cast<Map<String, dynamic>>();
  // « 2850.5 » → 2 850 500 000 micro-unités.
  int micros(Object rate) {
    final [whole, ...rest] = (rate as String).split('.');
    final frac = (rest.isEmpty ? '' : rest.single).padRight(6, '0');
    return int.parse(whole) * ExchangeRate.scale + int.parse(frac);
  }

  group('pas de 500 FC', () {
    for (final c in cases('roundToStep')) {
      test('${c['inCents']} → ${c['outCents']}', () {
        expect(
          CounterCashRounding.nearestCdfStep(c['inCents'] as int),
          c['outCents'],
        );
      });
    }
  });

  group('A : frais en dollars réglé en francs', () {
    for (final c in cases('francsForDollars')) {
      test(c['name'] as String, () {
        final r = CounterConversion.francsForDollars(
          c['usdInCents'] as int,
          micros(c['rate']!),
        );
        expect(r.collectedCdfCents, c['collectedInCents']);
        expect(r.roundingCdfCents, c['roundingInCents']);
      });
    }
  });

  group('A bis : acompte en francs', () {
    for (final c in cases('francDeposit')) {
      test(c['name'] as String, () {
        final r = CounterConversion.francDeposit(
          c['francsInCents'] as int,
          c['remainingUsdInCents'] as int,
          micros(c['rate']!),
        );
        expect(r.allocationUsdCents, c['allocationInCents']);
        expect(r.collectedCdfCents, c['collectedInCents']);
        expect(r.roundingCdfCents, c['roundingInCents']);
        expect(r.settles, c['settles']);
      });
    }
  });

  group('B : frais en francs réglé en dollars', () {
    for (final c in cases('dollarsForFrancs')) {
      test(c['name'] as String, () {
        final r = CounterConversion.dollarsForFrancs(
          c['dueInCents'] as int,
          micros(c['rate']!),
        );
        expect(r.givenUsdCents, c['givenUsdInCents']);
        expect(r.changeCdfCents, c['changeGivenInCents']);
        expect(r.roundingCdfCents, c['roundingInCents']);
        expect(r.tenderRate, c['tenderRate']);
      });
    }
  });
}
