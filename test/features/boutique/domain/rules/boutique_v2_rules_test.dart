import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/boutique_cash_settlement.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/pending_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/sale_status.dart';

void main() {
  const key = ('p1', 'AGE_6');
  StockLevel level({
    int onHand = 0,
    int reserved = 0,
    int overdrawn = 0,
    bool opened = true,
  }) => StockLevel(
    productId: 'p1',
    size: 'AGE_6',
    onHand: onHand,
    reserved: reserved,
    overdrawn: overdrawn,
    opened: opened,
  );

  group('stock', () {
    test('disponible = rayon − réservé, jamais négatif', () {
      expect(level(onHand: 5, reserved: 2).available, 3);
      expect(level(onHand: 1, reserved: 4).available, 0);
    });

    test('état : pas ouvert, rupture, bas au seuil compris, disponible', () {
      expect(level(onHand: 9, opened: false).stateFor(5), StockState.notOpened);
      expect(level(onHand: 2, reserved: 2).stateFor(5), StockState.outOfStock);
      expect(level(onHand: 5).stateFor(5), StockState.low);
      expect(level(onHand: 6).stateFor(5), StockState.available);
    });

    test('la réception résorbe d’abord le manque', () {
      final after = level(overdrawn: 3).moved(physical: 10);
      expect((after.onHand, after.overdrawn), (7, 0));
    });
  });

  group('file en attente rejouée sur le serveur', () {
    Map<StockKey, StockLevel> replay(
      StockLevel? server,
      List<PendingStockFact> facts,
    ) => replayPendingStock({key: ?server}, facts);

    test('une vente en partie remise réserve le reste', () {
      final after = replay(level(onHand: 10), const [
        PendingSale(key, 1, quantity: 3, delivered: 1),
      ])[key]!;
      expect((after.onHand, after.reserved, after.available), (9, 2, 7));
    });

    test('la remise ultérieure ne change pas le disponible', () {
      final after = replay(level(onHand: 9, reserved: 2), const [
        PendingDelivery(key, 1, 2),
      ])[key]!;
      expect((after.onHand, after.reserved, after.available), (7, 0, 7));
    });

    test('un comptage absorbe ce qui le précède, pas ce qui le suit', () {
      final after = replay(level(onHand: 10), const [
        PendingSale(key, 30, quantity: 1, delivered: 1),
        PendingCount(key, 20, 8),
        PendingSale(key, 10, quantity: 2, delivered: 2),
      ])[key]!;
      expect(after.onHand, 7);
    });

    test('vendre avant l’ouverture ne crée aucun stock', () {
      final after = replay(null, const [
        PendingSale(key, 1, quantity: 2, delivered: 2),
        PendingReception(key, 2, 10),
      ])[key]!;
      expect((after.onHand, after.overdrawn, after.opened), (10, 0, true));
    });
  });

  group('règlement en espèces', () {
    final rate = ExchangeRate(
      base: 'USD',
      quote: 'CDF',
      rateMicros: 2850 * ExchangeRate.scale,
      effectiveFrom: DateTime.utc(2026),
    );
    final due = MoneyBag.from(const Money(1500, 'USD'));

    test('15 \$ à 2 850 : 43 000 FC, arrondi de +250 FC déclaré', () {
      final tender = BoutiqueCashSettlement.of(
        due: due,
        dollarsInCents: 0,
        usdToCdf: rate,
      )!.tenders.single;
      expect(tender.amountInCents, 4300000);
      expect(tender.roundingInCents, 25000);
      expect((tender.currency, tender.pivotCurrency), ('CDF', 'USD'));
    });

    test('en dollars : le montant exact, sans taux', () {
      final tender = BoutiqueCashSettlement.of(
        due: due,
        dollarsInCents: null,
        usdToCdf: null,
      )!.tenders.single;
      expect((tender.amountInCents, tender.roundingInCents), (1500, 0));
    });

    test('10 \$ donnés sur 15 : le reste en francs, un seul arrondi', () {
      final tenders = BoutiqueCashSettlement.of(
        due: due,
        dollarsInCents: 1000,
        usdToCdf: rate,
      )!.tenders;
      expect(
        [for (final t in tenders) (t.amountInCents, t.currency)],
        [(1000, 'USD'), (1450000, 'CDF')], // 5 \$ = 14 250 FC, au 500 FC
      );
      expect(tenders.last.roundingInCents, 25000);
    });

    test('en francs sans taux du jour : bloqué', () {
      expect(
        BoutiqueCashSettlement.of(due: due, dollarsInCents: 0, usdToCdf: null),
        isNull,
      );
    });

    test('la part tarifée en francs ne s’arrondit pas', () {
      final settled = BoutiqueCashSettlement.of(
        due: MoneyBag.of(const [Money(1500, 'USD'), Money(123400, 'CDF')]),
        dollarsInCents: 0,
        usdToCdf: rate,
      )!;
      final own = settled.tenders.singleWhere((t) => t.pivotCurrency == 'CDF');
      expect((own.amountInCents, own.roundingInCents), (123400, 0));
    });
  });

  test('statut : annulée > à remettre > remise', () {
    expect(
      SaleStatus.of(cancelled: true, remaining: [2]),
      SaleStatus.cancelled,
    );
    expect(
      SaleStatus.of(cancelled: false, remaining: [0, 1]),
      SaleStatus.toDeliver,
    );
    expect(
      SaleStatus.of(cancelled: false, remaining: [0]),
      SaleStatus.delivered,
    );
  });

  test(
    'tailles : ordre du barème, inconnues à la fin, barème inconnu = NONE',
    () {
      final sizes = ['XXL', 'AGE_10', 'AGE_4', 'M', 'S']
        ..sort(ArticleSizes.compare);
      expect(sizes, ['AGE_4', 'AGE_10', 'S', 'M', 'XXL']);
      expect(ArticleSizes.ageOf('AGE_12'), 12);
      expect(ArticleSizes.ageOf('XL'), isNull);
      expect(SizeScheme.fromWire('SHOE'), SizeScheme.none);
      expect(SizeScheme.none.stockKeys, [null]);
    },
  );
}
