import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/decimal_rate.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/tender_composition.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_reconciliation.dart';

/// Les 21 cas `reconciliation` des vecteurs du serveur
/// (`finance/v2/cash-conversion-vectors.json`) : la tablette refuse, avant
/// d'écrire, exactement ce que le serveur refuserait.
void main() {
  final vectors =
      jsonDecode(
            File(
              'test/fixtures/finance/v2/cash-conversion-vectors.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final cases = (vectors['reconciliation'] as List)
      .cast<Map<String, dynamic>>();

  Money money(Map<String, dynamic> m) =>
      Money.parse(m['amountInCents'] as int, m['currency'] as String);

  TenderDraft tender(Map<String, dynamic> t) {
    final rateText = t['rate'] as String?;
    return TenderDraft(
      amountInCents: t['amountInCents'] as int,
      currency: t['currency'] as String,
      pivotCurrency: (t['pivotCurrency'] as String?) ?? t['currency'] as String,
      rateMicros: rateText == null
          ? ExchangeRate.scale
          : DecimalRate.tryParse(rateText)!.roundedMicros,
      rateText: rateText,
      roundingInCents: (t['roundingInCents'] as int?) ?? 0,
    );
  }

  test('le fichier porte les 21 cas', () => expect(cases, hasLength(21)));

  for (final c in cases) {
    test('${c['name']} → ${c['outcome']}', () {
      final refusal = CounterReconciliation.verdict(
        method: c['method'] as String,
        allocations: [
          for (final a in c['allocations'] as List)
            money(a as Map<String, dynamic>),
        ],
        tenders: [
          for (final t in c['tenders'] as List)
            tender(t as Map<String, dynamic>),
        ],
        changeGiven: [
          for (final m in c['changeGiven'] as List)
            money(m as Map<String, dynamic>),
        ],
        checkReference: false,
      );
      expect(refusal?.code ?? 'ACCEPTED', c['outcome']);
    });
  }

  group('référence du mobile money', () {
    final allocations = [const Money(3300, 'USD')];
    const tenders = [
      TenderDraft(amountInCents: 3300, currency: 'USD', pivotCurrency: 'USD'),
    ];

    test('absente ou blanche : MOBILE_MONEY_REFERENCE_REQUIRED', () {
      for (final reference in [null, '', '   ']) {
        expect(
          CounterReconciliation.verdict(
            method: 'MOBILE_MONEY',
            allocations: allocations,
            tenders: tenders,
            externalReference: reference,
          ),
          CounterRefusal.mobileMoneyReferenceRequired,
        );
      }
    });

    test('présente : accepté ; en espèces, jamais exigée', () {
      expect(
        CounterReconciliation.verdict(
          method: 'MOBILE_MONEY',
          allocations: allocations,
          tenders: tenders,
          externalReference: 'MP240101.1234.A12345',
        ),
        isNull,
      );
      expect(
        CounterReconciliation.verdict(
          method: 'CASH',
          allocations: allocations,
          tenders: tenders,
        ),
        isNull,
      );
    });
  });

  group('DecimalRate', () {
    test('lit, rend et convertit au centime comme BigDecimal HALF_UP', () {
      final inverse = DecimalRate.tryParse('0.000350877193')!;
      expect(inverse.toDecimalString(), '0.000350877193');
      expect(inverse.roundedMicros, 351);
      expect(inverse.fitsMicros, isFalse);
      // 30 $ au taux inverse : 85 500,00 FC.
      expect(inverse.toPivot(3000), 8550000);
      expect(DecimalRate.tryParse('2850.5')!.fitsMicros, isTrue);
      expect(DecimalRate.fromMicros(2850500000).toDecimalString(), '2850.5');
      expect(DecimalRate.tryParse('-1'), isNull);
      expect(DecimalRate.tryParse('1e-3'), isNull);
    });
  });
}
