import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_window.dart';

void main() {
  ExpenseDateRange day(int y, int m, int d) =>
      ExpenseDateRange(from: DateTime(y, m, d), to: DateTime(y, m, d));

  group('ExpenseStatsWindow', () {
    test('jour → period=day&date', () {
      final window = ExpenseStatsWindow.of(
        const ExpensePeriod(granularity: ExpenseGranularity.day),
        day(2026, 12, 5),
      );
      expect(window.toQueryParameters(), {
        'period': 'day',
        'date': '2026-12-05',
      });
    });

    test('semaine → period=week&week ISO', () {
      final window = ExpenseStatsWindow.of(
        const ExpensePeriod(granularity: ExpenseGranularity.week),
        ExpenseDateRange(
          from: DateTime(2026, 11, 30),
          to: DateTime(2026, 12, 6),
        ),
      );
      expect(window.toQueryParameters(), {
        'period': 'week',
        'week': '2026-W49',
      });
    });

    test('mois → period=month&month', () {
      final window = ExpenseStatsWindow.of(
        const ExpensePeriod(),
        ExpenseDateRange(from: DateTime(2026, 3, 1), to: DateTime(2026, 3, 31)),
      );
      expect(window.toQueryParameters(), {
        'period': 'month',
        'month': '2026-03',
      });
    });

    test('année : sans id = la courante ; avec id = cette année', () {
      final range = day(2026, 9, 1);
      const year = ExpensePeriod(granularity: ExpenseGranularity.schoolYear);
      expect(ExpenseStatsWindow.of(year, range).toQueryParameters(), {
        'period': 'year',
      });
      expect(
        ExpenseStatsWindow.of(
          year,
          range,
          academicYearId: 'y-0',
        ).toQueryParameters(),
        {'period': 'year', 'academicYearId': 'y-0'},
      );
    });

    test('semaine ISO aux bords d\'année', () {
      // Le 1er janvier 2027 est un vendredi : il appartient à 2026-W53.
      expect(ExpenseStatsWindow.isoWeekOf(DateTime(2027, 1, 1)), '2026-W53');
      // Le 29 décembre 2025 est un lundi : 2026-W01.
      expect(ExpenseStatsWindow.isoWeekOf(DateTime(2025, 12, 29)), '2026-W01');
      expect(ExpenseStatsWindow.isoWeekOf(DateTime(2026, 1, 4)), '2026-W01');
      expect(ExpenseStatsWindow.isoWeekOf(DateTime(2026, 12, 28)), '2026-W53');
    });
  });
}
