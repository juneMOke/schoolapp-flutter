import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/expense/data/stats/expense_stats_wire.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';

import 'expense_stats_fixture.dart';

void main() {
  group('ExpenseStatsWire.dashboard', () {
    test('lit le contexte, les blocs dans l\'ordre du serveur et le stock', () {
      final dashboard = ExpenseStatsWire.dashboard(
        expenseStatsJson(
          usd: expenseBlockJson(
            'USD',
            disbursed: 23000,
            committed: 26450,
            pending: 8000,
            transfers: 50000,
            byType: [
              {
                'typeId': 't-1',
                'code': 'ELECTRICITE',
                'label': 'Électricité & eau',
                'amount': 49450,
                'count': 2,
                'sharePercent': 100,
                'rank': 1,
              },
            ],
            trend: {
              'percent': -12,
              'unavailableReason': null,
              'current': {
                'from': '2026-12-01',
                'to': '2026-12-22',
                'amount': 49450,
              },
              'previous': {
                'from': '2026-11-01',
                'to': '2026-11-22',
                'amount': 56000,
              },
            },
          ),
        ),
      );

      expect(
        dashboard.context.generatedAt,
        DateTime.utc(2026, 12, 22, 14, 3, 11),
      );
      expect(dashboard.academicYearId, 'year-1');
      expect(dashboard.today, DateTime(2026, 12, 22));
      expect(dashboard.granularity, 'day');
      expect(dashboard.currencies.map((b) => b.currency), ['CDF', 'USD']);

      final usd = dashboard.currencies.last;
      expect(usd.disbursed.amount, 23000);
      expect(usd.committed.amount, 26450);
      expect(usd.total.amount, 49450);
      expect(usd.pending.amount, 8000);
      expect(usd.transfers.amount, 50000);
      expect(usd.trend.percent, -12);
      expect(usd.trend.previous!.amount, 56000);
      expect(usd.byType.single.label, 'Électricité & eau');
      expect(usd.series.last.current, isTrue);
      expect(usd.series.last.total, 49450);

      expect(dashboard.backlog.map((l) => l.currency), ['CDF', 'USD']);
      expect(dashboard.backlog.last.tally.amount, 26450);
      expect(dashboard.oldestApproved!.expenseNumber, 'DEP-000123');
      expect(dashboard.oldestApproved!.expenseDate, DateTime(2026, 10, 14));
      expect(dashboard.toVisa, 2);
      expect(dashboard.flagged, 1);
      expect(dashboard.isEmpty, isFalse);
      expect(dashboard.hasBacklog, isTrue);
    });

    test('une raison de tendance inconnue se tait, sans échouer', () {
      final dashboard = ExpenseStatsWire.dashboard(
        expenseStatsJson(
          usd: expenseBlockJson(
            'USD',
            trend: {
              'percent': null,
              'unavailableReason': 'SOMETHING_NEW',
              'current': {
                'from': '2026-12-01',
                'to': '2026-12-22',
                'amount': 0,
              },
            },
          ),
        ),
      );
      final trend = dashboard.currencies.last.trend;
      expect(trend.percent, isNull);
      expect(trend.gap, isNull);
      expect(trend.previous, isNull);
    });

    test('rien nulle part : tableau vide, sans plus ancienne', () {
      final dashboard = ExpenseStatsWire.dashboard(
        expenseStatsJson(
          backlog: {
            'currencies': [
              {'currency': 'CDF', 'amount': 0, 'count': 0},
              {'currency': 'USD', 'amount': 0, 'count': 0},
            ],
            'oldest': null,
          },
        ),
      );
      expect(dashboard.isEmpty, isTrue);
      expect(dashboard.hasBacklog, isFalse);
      expect(dashboard.oldestApproved, isNull);
    });

    test('un dépôt en banque seul rend la fenêtre non vide', () {
      final dashboard = ExpenseStatsWire.dashboard(
        expenseStatsJson(cdf: expenseBlockJson('CDF', transfers: 500000)),
      );
      expect(dashboard.isEmpty, isFalse);
      expect(dashboard.currencies.first.total, ExpenseStatsTally.zero);
    });

    test('un agrégat obligatoire absent lève, jamais un zéro silencieux', () {
      final json = expenseStatsJson();
      (json['currencies'] as List).first.remove('disbursed');
      expect(
        () => ExpenseStatsWire.dashboard(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('une liste de devises absente lève, jamais « aucune dépense »', () {
      final json = expenseStatsJson()..remove('currencies');
      expect(
        () => ExpenseStatsWire.dashboard(json),
        throwsA(isA<FormatException>()),
      );
      final noBacklog = expenseStatsJson()..['backlog'] = <String, dynamic>{};
      expect(
        () => ExpenseStatsWire.dashboard(noBacklog),
        throwsA(isA<FormatException>()),
      );
    });

    test('un today absent lève', () {
      final json = expenseStatsJson()..remove('today');
      expect(
        () => ExpenseStatsWire.dashboard(json),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
