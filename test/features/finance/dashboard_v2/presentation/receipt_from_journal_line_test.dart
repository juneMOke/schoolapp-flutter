import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/models/fin_journal_models.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/receipt_from_journal_line.dart';

void main() {
  final page = FinJournalPageModel.fromJson(
    jsonDecode(
          File(
            'test/fixtures/finance/dashboard_v2/fin_journal_page_response.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  ).toEntity();

  test('un croisement : les parts sont dans la devise du frais (A7)', () {
    final line = page.lines.firstWhere((l) => l.isConverted);
    final model = receiptFromJournalLine(line);

    expect(model.amount.currency, 'USD');
    expect(model.convertedFrom, 'CDF');
    expect(model.allocationsByCurrency.keys, ['CDF']);
    final sum = model.allocations.fold<int>(
      0,
      (acc, a) => acc + a.amount.amountInCents,
    );
    expect(sum, 62700000);
  });

  test('sans croisement : les parts restent dans la devise reçue', () {
    final line = page.lines.firstWhere(
      (l) => !l.isConverted && l.feeItems.isNotEmpty,
    );
    final model = receiptFromJournalLine(line);
    expect(model.allocationsByCurrency.keys, [line.amount.currency]);
  });

  test('le taux inverse d un tender (A2) se lit 1 \$ = 2 850 FC', () {
    expect(FinDashLabels.rate(0.000350877193), FinDashLabels.rate(2850));
  });

  test('un rendu nul n est pas montré', () {
    final line = page.lines.first;
    final withZero = FinJournalLine(
      paymentId: line.paymentId,
      tenderId: line.tenderId,
      paidAt: line.paidAt,
      amount: line.amount,
      changeGiven: const [Money(0, 'CDF'), Money(50000, 'CDF')],
    );
    expect(receiptFromJournalLine(withZero).changeGiven, const [
      Money(50000, 'CDF'),
    ]);
  });
}
