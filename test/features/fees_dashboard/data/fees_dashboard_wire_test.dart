import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/fees_dashboard/data/fees_dashboard_wire.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';

import '../fixtures/fees_fixtures.dart';

void main() {
  group('tableau de bord', () {
    test('lit chaque devise en devise reçue, sans conversion', () {
      final dashboard = feesDashboardFixture();

      expect(dashboard.receiptCount, 63);
      expect(dashboard.granularity, 'day');
      expect(dashboard.zone, 'Africa/Kinshasa');
      expect(dashboard.context.schoolYear, '2026-2027');
      expect(dashboard.currencies.map((b) => b.currency), ['CDF', 'USD']);

      final usd = dashboard.currencies.last;
      expect(usd.total, 428100);
      expect(usd.receiptCount, 34);
      expect(usd.averageTicket, 12591);
      expect(usd.series, hasLength(7));
      expect(usd.series.first.total, 0, reason: 'un jour vide reste une barre');
      expect(usd.series.last.current, isTrue);
      expect(usd.bestBucket?.sharePercent, 34);
    });

    test('Σ par rubrique = total de la devise, au centime', () {
      for (final block in feesDashboardFixture().currencies) {
        final sum = block.byFeeCode.fold<int>(0, (s, f) => s + f.amount);
        expect(sum, block.total, reason: block.currency);
      }
    });

    test('la tendance porte ses deux plages, en dates civiles', () {
      final trend = feesDashboardFixture().currencies.last.trend;

      expect(trend.percent, 34);
      expect(trend.unavailableReason, isNull);
      expect(trend.current?.from, DateTime(2026, 9, 5));
      expect(trend.previous?.from, DateTime(2026, 8, 29));
      expect(trend.previous?.total, 318300);
      expect(trend.previous?.isSingleDay, isTrue);
    });

    test('NOT_STARTED est lu ; une cause inconnue se tait', () {
      expect(
        FeesTrendUnavailableReason.fromWire('NOT_STARTED'),
        FeesTrendUnavailableReason.notStarted,
      );
      expect(
        FeesTrendUnavailableReason.fromWire('previous_period_empty'),
        FeesTrendUnavailableReason.previousPeriodEmpty,
      );
      expect(FeesTrendUnavailableReason.fromWire('SOMETHING_NEW'), isNull);
      expect(FeesTrendUnavailableReason.fromWire(null), isNull);
    });

    test('une tendance sans plage comparable', () {
      final json = feesDashboardJson();
      final usd = (json['currencies'] as List).last as Map<String, dynamic>;
      usd['trend'] = {
        'percent': null,
        'unavailableReason': 'BEFORE_SCHOOL_YEAR',
        'current': {'from': '2026-09-01', 'to': '2026-09-05', 'total': 1},
        'previous': null,
      };
      final trend = FeesDashboardWire.dashboard(json).currencies.last.trend;

      expect(trend.hasPercent, isFalse);
      expect(
        trend.unavailableReason,
        FeesTrendUnavailableReason.beforeSchoolYear,
      );
      expect(trend.previous, isNull);
    });

    test('un champ obligatoire absent lève plutôt que de rendre zéro', () {
      final json = feesDashboardJson();
      ((json['currencies'] as List).first as Map).remove('total');

      expect(() => FeesDashboardWire.dashboard(json), throwsFormatException);
    });

    test('un tableau sans aucun reçu est vide', () {
      final json = feesDashboardJson();
      for (final block in json['currencies'] as List) {
        (block as Map)['receiptCount'] = 0;
      }
      expect(FeesDashboardWire.dashboard(json).isEmpty, isTrue);
      expect(feesDashboardFixture().isEmpty, isFalse);
    });
  });

  group('liste', () {
    test('un paiement mixte fait deux lignes sous le même numéro', () {
      final page = feesPaymentsFixture();
      final mixed = page.items.where((p) => p.paymentId == 'p2').toList();

      expect(mixed, hasLength(2));
      expect(mixed.map((p) => p.receiptNumber).toSet(), {'FA-2026-0412'});
      expect(mixed.map((p) => p.currency), ['USD', 'CDF']);
      expect(mixed.map((p) => p.tenderId).toSet(), hasLength(2));
    });

    test('rubriques en devise reçue, statut acompte / soldé', () {
      final first = feesPaymentsFixture().items.first;

      expect(first.feeCodes.map((f) => f.code), ['TUITION', 'SUPPLIES']);
      expect(first.feeCodes.first.statusAfter, FeesFeeCodeStatus.partial);
      expect(first.feeCodes.last.statusAfter, FeesFeeCodeStatus.paid);
      expect(first.feeCodes.fold<int>(0, (s, f) => s + f.amount), first.amount);
    });

    test('rattrapage sans pièce, non affecté, part non ventilée', () {
      final last = feesPaymentsFixture().items.last;

      expect(last.receiptNumber, isNull);
      expect(last.classroomId, isNull);
      expect(last.collectedBy, isNull);
      expect(last.feeCodes.single.code, isNull);
      expect(last.feeCodes.single.statusAfter, isNull);
    });

    test('totaux par devise sous filtre, jamais additionnés', () {
      final page = feesPaymentsFixture();

      expect(page.totalElements, 4);
      expect(page.withoutReceiptNumber, 1);
      expect(page.totals, const [
        FeesCurrencyTotal(currency: 'CDF', amount: 11500000, lines: 1),
        FeesCurrencyTotal(currency: 'USD', amount: 75800, lines: 3),
      ]);
    });

    test('un statut inconnu ne devient ni soldé ni acompte', () {
      expect(FeesFeeCodeStatus.fromWire('LATE'), isNull);
    });
  });
}
