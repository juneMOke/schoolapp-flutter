import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_closing_rules.dart';

/// Les vecteurs du serveur, copiés à l'octet (`treasury/calendar-vectors`) :
/// les deux côtés tiennent le même calendrier de caisse et les mêmes ids.
void main() {
  final vectors =
      jsonDecode(
            File(
              'test/fixtures/treasury/calendar-vectors.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  List<Map<String, dynamic>> cases(String key) =>
      (vectors[key] as List).cast<Map<String, dynamic>>();
  DateTime day(Object? value) => DateTime.parse(value! as String);

  test('la journée de caisse d un jour, la suivante et la précédente', () {
    final min = DateTime(2020);
    final today = DateTime(2030);
    for (final c in cases('cashDays')) {
      expect(CashClosingRules.cashDayOf(day(c['day'])), day(c['cashDay']));
      expect(
        CashClosingRules.step(day(c['day']), 1, min: min, today: today),
        day(c['next']),
        reason: 'après ${c['day']}',
      );
      expect(
        CashClosingRules.step(day(c['day']), -1, min: min, today: today),
        day(c['previous']),
        reason: 'avant ${c['day']}',
      );
    }
  });

  test('les ids que la tablette calcule sont ceux du serveur', () {
    var checked = 0;
    for (final c in cases('reportIds')) {
      final from = day(c['from']);
      final to = day(c['to']);
      final id = switch (c['kind']) {
        'DAILY' => CashReportIds.daily(from),
        'WEEKLY' => CashReportIds.weekly(from, to),
        'MONTHLY' => CashReportIds.monthly(from, to),
        // Année et période passent par le serveur.
        _ => null,
      };
      if (id == null) continue;
      expect(id, c['id']);
      checked++;
    }
    expect(checked, greaterThanOrEqualTo(5));
  });
}
