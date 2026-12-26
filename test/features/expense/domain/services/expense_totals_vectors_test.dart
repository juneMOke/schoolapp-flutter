import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_age.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_school_year.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';

/// Les vecteurs du back, copiés à l'octet depuis
/// `src/test/resources/expense/totals-vectors.json` : les mêmes cas sont
/// rejoués des deux côtés.
void main() {
  final vectors =
      jsonDecode(
            File(
              'test/fixtures/expense/totals-vectors.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  List<Map<String, dynamic>> section(String name) =>
      (vectors[name] as List).cast<Map<String, dynamic>>();

  Expense expenseOf(Map<String, dynamic> raw) {
    final visa = raw['visaStatus'] as String?;
    final mode = visa == null
        ? ExpenseMode.authorization
        : ExpenseMode.declaration;
    return Expense(
      id: raw['id'] as String,
      number: 'DEP-${raw['id']}',
      typeId: raw['typeCode'] as String,
      title: 'x',
      amountInCents: raw['amountInCents'] as int,
      currency: raw['currency'] as String,
      status: ExpenseStatus.fromWire(raw['status'] as String),
      expenseDate: ExpenseDay.tryParse(raw['expenseDate'] as String)!,
      paidOn: ExpenseDay.tryParse(raw['paidOn'] as String?),
      clientUpdatedAt: DateTime.utc(2026, 9),
      deletedAt: raw['deleted'] == true ? DateTime.utc(2026, 9, 20) : null,
      mode: mode,
      visaStatus: ExpenseVisaStatus.fromWire(visa, mode: mode),
    );
  }

  group('tuiles', () {
    for (final vector in section('tiles')) {
      test(vector['name'], () {
        final window = vector['window'] as Map<String, dynamic>?;
        final range = window == null
            ? null
            : ExpenseDateRange(
                from: DateTime.parse(window['from'] as String),
                to: DateTime.parse(window['to'] as String),
              );
        final expenses = [
          for (final raw in (vector['expenses'] as List))
            expenseOf(raw as Map<String, dynamic>),
        ];
        final expected = vector['expected'] as Map<String, dynamic>;
        expect(expected.keys, {
          for (final t in ExpenseTile.values) t.wireValue,
        });
        for (final tile in ExpenseTile.values) {
          final want = expected[tile.wireValue] as Map<String, dynamic>;
          final got = ExpenseTiles.read(
            tile,
            expenses,
            range: range,
            typeCodeOf: (e) => e.typeId,
          );
          expect(
            [for (final e in got.expenses) e.id],
            unorderedEquals(want['ids'] as List),
            reason: tile.wireValue,
          );
          expect(got.offExpenseCount, want['offExpenseCount']);
          expect(
            {
              for (final MapEntry(:key, :value) in got.byCurrency.entries)
                key: {'amount': value.amountInCents, 'count': value.count},
            },
            want['currencies'],
            reason: tile.wireValue,
          );
        }
      });
    }
  });

  group('âges', () {
    for (final vector in section('ages')) {
      test(vector['name'], () {
        final age = ExpenseAge.sinceInstant(
          DateTime.parse(vector['since'] as String),
          today: DateTime.parse(vector['today'] as String),
        );
        final expected = vector['expected'] as Map<String, dynamic>;
        expect(age.days, expected['days']);
        expect(age.level.wireValue, expected['wait']);
      });
    }
  });

  group('année scolaire', () {
    for (final vector in section('schoolYears')) {
      test(vector['name'], () {
        final range = ExpenseSchoolYear.rangeOf(
          DateTime.parse(vector['yearStartDate'] as String),
          today: DateTime(2026, 9, 10),
        );
        final expected = vector['expected'] as Map<String, dynamic>;
        expect(range.fromKey, expected['from']);
        expect(range.toKey, expected['to']);
        for (final MapEntry(:key, :value)
            in (expected['contains'] as Map<String, dynamic>).entries) {
          expect(range.containsKey(key), value, reason: key);
        }
      });
    }

    test('sans date de rentrée : l’année de septembre du jour', () {
      expect(
        ExpenseSchoolYear.rangeOf(null, today: DateTime(2026, 8, 31)).fromKey,
        '2025-09-01',
      );
    });
  });
}
