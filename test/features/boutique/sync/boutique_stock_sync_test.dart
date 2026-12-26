import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_delivery_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_pull_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_write_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_stock_dao.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_lot_outbox_handler.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_sale_pull_models.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_sale_sync_models.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_stock_sync_models.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  late Database db;
  late _MockDio dio;
  late BoutiqueStockDao stock;
  late BoutiqueDeliveryDao deliveries;
  late BoutiqueStockGestureOutboxHandler gestureHandler;
  late BoutiqueDeliveryOutboxHandler deliveryHandler;
  var seq = 0;

  const key = ('P', 'AGE_6');
  const now = 1766570400000; // 2025-12-24T10:00:00Z

  setUpAll(() => registerFallbackValue(Options()));

  setUp(() async {
    seq = 0;
    db = await openFullOfflineDb();
    dio = _MockDio();
    stock = BoutiqueStockDao(db);
    deliveries = BoutiqueDeliveryDao(db);
    gestureHandler = BoutiqueStockGestureOutboxHandler(
      dao: stock,
      dio: dio,
      outbox: OutboxDao(db),
      extras: const {},
      now: () => now + 5000,
    );
    deliveryHandler = BoutiqueDeliveryOutboxHandler(
      dao: deliveries,
      dio: dio,
      outbox: OutboxDao(db),
      extras: const {},
      now: () => now + 5000,
    );
    await db.insert('ref_boutique_articles', {
      'id': 'A',
      'school_id': 'E1',
      'academic_year_id': 'ay',
      'code': 'POLO',
      'label': 'Polo',
      'family': 'UNIFORME',
      'pricing_mode': 'PRIX_UNIQUE',
      'unit_price_in_cents': 1000,
      'currency': 'USD',
      'product_id': 'P',
      'stock_tracked': 1,
      'size_scheme': 'AGE',
    });
  });
  tearDown(() => db.close());

  Future<void> level(int onHand, {int reserved = 0, int version = 1}) =>
      stock.applyPulled(
        [
          StockLevelDto(
            productId: 'P',
            size: 'AGE_6',
            onHand: onHand,
            reserved: reserved,
            opened: true,
            version: version,
          ),
        ],
        schoolId: 'E1',
        nowMs: now,
      );

  Future<void> sale({
    int quantity = 3,
    int delivered = 1,
    String status = 'PENDING_SYNC',
  }) async {
    await db.insert('boutique_sales', {
      'id': 'V',
      'school_id': 'E1',
      'academic_year_id': 'ay',
      'sold_at': boutiqueWireInstant(now - 1000),
      'sync_status': status,
    });
    await db.insert('boutique_sale_lines', {
      'id': 'L',
      'sale_id': 'V',
      'article_id': 'A',
      'article_label': 'Polo',
      'size': 'AGE_6',
      'quantity': quantity,
      'unit_price_in_cents': 1000,
      'line_total_in_cents': 1000 * quantity,
      'currency': 'USD',
      'delivered_quantity': delivered,
    });
  }

  Future<Map<String, int>> deliver(int quantity) => deliveries.record(
    saleId: 'V',
    quantities: {'L': quantity},
    newId: () => 'd${seq++}',
    schoolId: 'E1',
    authorId: 'u1',
    authorName: 'KABILA',
    nowMs: now,
  );

  Future<void> gesture(
    StockGestureKind kind,
    int quantity, {
    int? expected,
    String id = 'g1',
    int at = now,
  }) => stock.recordGesture(
    id: id,
    outboxEntryId: 'o-$id',
    draft: StockGestureDraft(
      kind: kind,
      articleId: 'A',
      productId: 'P',
      articleLabel: 'Polo',
      sizes: [
        StockGestureSize(size: 'AGE_6', quantity: quantity, expected: expected),
      ],
    ),
    schoolId: 'E1',
    authorId: 'u1',
    authorName: null,
    nowMs: at,
  );

  Future<OutboxEntry> entry(String type) async => OutboxEntry.fromMap(
    (await db.query(
      'outbox',
      where: 'aggregate_type = ?',
      whereArgs: [type],
      orderBy: 'created_at DESC',
    )).first,
  );

  void answer(Object? body) =>
      when(
        () => dio.post<Object?>(
          any(),
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/'),
          statusCode: 200,
          data: body,
        ),
      );

  Map<String, dynamic> sentBody() =>
      verify(
            () => dio.post<Object?>(
              any(),
              data: captureAny(named: 'data'),
              options: any(named: 'options'),
            ),
          ).captured.single
          as Map<String, dynamic>;

  Map<String, dynamic> result(
    String id, {
    String status = 'APPLIED',
    String? code,
    bool retryable = false,
    int? onHand,
  }) => {
    'results': [
      {
        'id': id,
        'status': status,
        'code': code,
        'retryable': retryable,
        'stockLevels': [
          if (onHand != null)
            {
              'productId': 'P',
              'size': 'AGE_6',
              'onHand': onHand,
              'reserved': 0,
              'opened': true,
              'version': 9,
            },
        ],
      },
    ],
  };

  group('niveaux', () {
    test('une version plus ancienne n’écrase pas une plus récente', () async {
      await level(8, version: 5);
      await level(20, version: 4);
      expect((await stock.levels('E1'))[key]!.onHand, 8);
      expect(await stock.levels('E2'), isEmpty);
    });

    test(
      'vente, remise et réception en file se lisent tout de suite',
      () async {
        await level(10);
        await sale();
        var shown = (await stock.levels('E1'))[key]!;
        expect((shown.onHand, shown.reserved), (9, 2));

        expect(await deliver(2), {'L': 2});
        shown = (await stock.levels('E1'))[key]!;
        expect((shown.onHand, shown.reserved, shown.available), (7, 0, 7));

        await gesture(StockGestureKind.reception, 5);
        expect((await stock.levels('E1'))[key]!.onHand, 12);
      },
    );
  });

  test('horloge de l’appareil en retard : une vente d’après le comptage '
      'sort bien du rayon', () async {
    // Le serveur a une heure d'avance ; le comptage date d'il y a un quart
    // d'heure, la vente d'il y a une seconde.
    const hour = 3600000;
    await stock.saveClockSkew(serverMs: now + hour, nowMs: now);
    await stock.applyPulled(
      [
        StockLevelDto(
          productId: 'P',
          size: 'AGE_6',
          onHand: 10,
          reserved: 0,
          opened: true,
          version: 1,
          countedAt: boutiqueWireInstant(now + hour - 900000),
        ),
      ],
      schoolId: 'E1',
      nowMs: now,
    );
    await sale(quantity: 1);
    expect((await stock.levels('E1'))[key]!.onHand, 9);
  });

  group('remises', () {
    test('jamais plus que le reste ; un second appui ne remet rien', () async {
      await sale();
      expect(await deliver(9), {'L': 2});
      expect(await deliver(9), isEmpty);
      expect(await db.query('outbox'), hasLength(1));
      final line = (await db.query('boutique_sale_lines')).single;
      expect(line['delivered_quantity'], 3);
    });

    test('attend la vente encore en file', () async {
      await sale();
      await OutboxDao(db).enqueue(
        const OutboxEntry(
          id: 'o-sale',
          aggregateType: BoutiqueSaleWriteDao.aggregateType,
          aggregateId: 'V',
          operation: .create,
          payload: '{"authorId":"u1"}',
          createdAt: now - 1000,
        ),
      );
      await deliver(1);
      final sent = await deliveryHandler.dispatch(
        await entry(BoutiqueDeliveryDao.aggregateType),
      );
      expect(sent.outcome, OutboxDispatchOutcome.blocked);
      verifyZeroInteractions(dio);
    });

    test('vente inconnue du serveur : en attente, rien n’est perdu', () async {
      await sale(status: 'SYNCED');
      await deliver(1);
      answer(
        result(
          'd0',
          status: 'REJECTED',
          code: 'SALE_NOT_YET_SYNCED',
          retryable: true,
        ),
      );
      final sent = await deliveryHandler.dispatch(
        await entry(BoutiqueDeliveryDao.aggregateType),
      );
      expect(sent.outcome, OutboxDispatchOutcome.blocked);
      final line = (await db.query('boutique_sale_lines')).single;
      expect(line['delivered_quantity'], 2);
    });

    test(
      'refus définitif : l’article redevient à remettre, une fois',
      () async {
        await sale(status: 'SYNCED');
        await deliver(1);
        answer(result('d0', status: 'REJECTED', code: 'UNKNOWN_SALE_LINE'));
        final queued = await entry(BoutiqueDeliveryDao.aggregateType);
        expect(
          (await deliveryHandler.dispatch(queued)).outcome,
          OutboxDispatchOutcome.failed,
        );
        await deliveryHandler.dispatch(queued);
        final line = (await db.query('boutique_sale_lines')).single;
        expect(line['delivered_quantity'], 1);
      },
    );

    test('une vente absente de l’appareil se remet depuis la fiche', () async {
      expect(await deliver(2), isEmpty);
      final written = await deliveries.record(
        saleId: 'V',
        quantities: {'L': 2},
        newId: () => 'd${seq++}',
        schoolId: 'E1',
        authorId: 'u1',
        authorName: null,
        nowMs: now,
        served: true,
      );
      expect(written, {'L': 2});
      expect(await db.query('outbox'), hasLength(1));
    });

    test('refusée puis acceptée : l’article est de nouveau remis', () async {
      await sale(status: 'SYNCED');
      await deliver(1);
      await deliveries.markFailed('d0', 'X');
      expect(
        (await db.query('boutique_sale_lines')).single['delivered_quantity'],
        1,
      );
      const accepted = BoutiqueLotResult(id: 'd0', applied: true);
      await deliveries.applyAck(accepted, schoolId: 'E1', nowMs: now);
      await deliveries.applyAck(accepted, schoolId: 'E1', nowMs: now);
      expect(
        (await db.query('boutique_sale_lines')).single['delivered_quantity'],
        2,
      );
    });

    test('une descente de la vente garde la remise encore en file', () async {
      await sale(status: 'SYNCED');
      await deliver(1);
      await BoutiqueSalePullDao(db).applySales(
        [
          BoutiqueSaleDeltaDto.fromJson({
            'id': 'V',
            'academicYearId': 'ay',
            'soldAt': '2025-12-24T09:59:59Z',
            'serverUpdatedAt': '2025-12-24T10:00:00Z',
            'cancelledAt': '2025-12-24T10:30:00Z',
            'cancellationReasonCode': 'DUPLICATE',
            'lines': [
              {
                'id': 'L',
                'articleId': 'A',
                'size': 'AGE_6',
                'quantity': 3,
                'unitPriceInCents': 1000,
                'lineTotalInCents': 3000,
                'currency': 'USD',
                'deliveredQuantity': 1,
              },
            ],
          }),
        ],
        schoolId: 'E1',
        nowMs: now,
      );
      final line = (await db.query('boutique_sale_lines')).single;
      expect(line['delivered_quantity'], 2);
      final row = (await db.query('boutique_sales')).single;
      expect(row['cancellation_reason_code'], 'DUPLICATE');
      expect(await deliver(1), isEmpty, reason: 'vente annulée');
    });
  });

  group('gestes de stock', () {
    test('une réception ne s’arrête pas derrière un geste retenu', () async {
      await gesture(StockGestureKind.opening, 2);
      await gesture(StockGestureKind.reception, 5, id: 'g2', at: now + 1);
      final last = (await db.query('outbox', orderBy: 'rowid DESC')).first;
      answer(result('g2', onHand: 5));
      final sent = await gestureHandler.dispatch(OutboxEntry.fromMap(last));
      expect(sent.outcome, OutboxDispatchOutcome.acked);
    });

    test(
      'envoie un geste, daté de l’envoi, et prend le niveau rendu',
      () async {
        await level(10);
        await gesture(StockGestureKind.reception, 5);
        answer(result('g1', onHand: 15));
        final sent = await gestureHandler.dispatch(
          await entry(BoutiqueStockDao.gestureAggregate),
        );
        expect(sent.outcome, OutboxDispatchOutcome.acked);
        final body = sentBody();
        expect(body['authorId'], 'u1');
        expect(body['sentAt'], boutiqueWireInstant(now + 5000));
        expect((body['gestures'] as List).single, {
          'kind': 'RECEPTION',
          'id': 'g1',
          'articleId': 'A',
          'recordedAt': boutiqueWireInstant(now),
          'supplier': null,
          'sizes': [
            {'size': 'AGE_6', 'quantity': 5},
          ],
        });
        expect((await stock.levels('E1'))[key]!.onHand, 15);
      },
    );

    test(
      'un écart et un comptage de départ exigent le droit de corriger',
      () async {
        Future<ModuleAccess?> access() async => gestureHandler.writeAccessFor(
          await entry(BoutiqueStockDao.gestureAggregate),
        );
        await gesture(StockGestureKind.inventory, 10, expected: 10);
        expect(await access(), kBoutiqueStockWriteAccess);
        await gesture(
          StockGestureKind.inventory,
          8,
          expected: 10,
          id: 'g2',
          at: now + 1,
        );
        expect(await access(), kBoutiqueStockAdjustAccess);
        await gesture(StockGestureKind.opening, 8, id: 'g3', at: now + 2);
        expect(await access(), kBoutiqueStockAdjustAccess);
      },
    );

    test('droit refusé dans le lot : retenu, le geste reste en file', () async {
      await gesture(StockGestureKind.opening, 8);
      answer(result('g1', status: 'REJECTED', code: 'STOCK_ADJUST_FORBIDDEN'));
      final sent = await gestureHandler.dispatch(
        await entry(BoutiqueStockDao.gestureAggregate),
      );
      expect(sent.permissionDenied, isTrue);
      final row = (await db.query('boutique_stock_gestures')).single;
      expect(row['sync_status'], 'PENDING_SYNC');
    });

    test('refus définitif : gardé avec sa raison, hors du stock', () async {
      await level(10);
      await gesture(StockGestureKind.opening, 8);
      answer(result('g1', status: 'REJECTED', code: 'STOCK_ALREADY_OPENED'));
      final sent = await gestureHandler.dispatch(
        await entry(BoutiqueStockDao.gestureAggregate),
      );
      expect(sent.outcome, OutboxDispatchOutcome.failed);
      final row = (await db.query('boutique_stock_gestures')).single;
      expect(row['sync_error'], 'STOCK_ALREADY_OPENED');
      expect((await stock.levels('E1'))[key]!.onHand, 10);
    });

    test('un inventaire attend le comptage de départ', () async {
      await gesture(StockGestureKind.opening, 8);
      await gesture(
        StockGestureKind.inventory,
        8,
        expected: 8,
        id: 'g2',
        at: now + 1,
      );
      final sent = await gestureHandler.dispatch(
        await entry(BoutiqueStockDao.gestureAggregate),
      );
      expect(sent.outcome, OutboxDispatchOutcome.blocked);
    });

    test('réponse sans résultat pour le geste : à retenter', () async {
      await gesture(StockGestureKind.reception, 5);
      answer({'results': <Object?>[]});
      final sent = await gestureHandler.dispatch(
        await entry(BoutiqueStockDao.gestureAggregate),
      );
      expect(sent.outcome, OutboxDispatchOutcome.retry);
    });
  });

  group('envoi d’une vente', () {
    Map<String, dynamic> frozen({int? contract}) => {
      'authorId': 'u1',
      'sale': {
        'id': 'V',
        'academicYearId': 'ay',
        'amounts': [
          {'amountInCents': 1500, 'currency': 'USD'},
        ],
        'tenders': [
          {
            'amountInCents': 4300000,
            'currency': 'CDF',
            'rate': 2850.0,
            'pivotCurrency': 'USD',
            'roundingInCents': 25000,
          },
        ],
        'soldAt': '2025-12-24T10:00:00Z',
        'saleContract': ?contract,
      },
      'lines': [
        {
          'id': 'L',
          'articleId': 'A',
          'size': 'AGE_6',
          'quantity': 3,
          'unitPriceInCents': 500,
          'lineTotalInCents': 1500,
          'currency': 'USD',
          'deliveredQuantity': 1,
        },
      ],
    };

    test('v2 : lignes, arrondi et heure d’envoi survivent au gel', () {
      final request = BoutiqueSaleRequest.fromJson(
        jsonDecode(jsonEncode(frozen(contract: 2))) as Map<String, dynamic>,
      ).readyToSend(now).toJson();
      final sale = request['sale'] as Map<String, dynamic>;
      expect(sale['saleContract'], 2);
      expect(sale['sentAt'], boutiqueWireInstant(now));
      expect(
        ((sale['tenders'] as List).single as Map)['roundingInCents'],
        25000,
      );
      final line = (request['lines'] as List).single as Map;
      expect((line['id'], line['deliveredQuantity']), ('L', 1));
    });

    test('une vente figée par la v1 part selon les règles v1', () {
      final request = BoutiqueSaleRequest.fromJson(
        frozen(),
      ).readyToSend(now).toJson();
      final sale = request['sale'] as Map<String, dynamic>;
      expect(sale.containsKey('saleContract'), isFalse);
      expect(sale.containsKey('sentAt'), isFalse);
      expect(
        ((sale['tenders'] as List).single as Map).containsKey(
          'roundingInCents',
        ),
        isFalse,
      );
    });

    test(
      'l’accusé pose l’heure retenue et le stock, sans double compte',
      () async {
        await level(10);
        await sale();
        await BoutiqueSaleWriteDao(db).applySaleAck(
          'V',
          BoutiqueSaleResponse.fromJson({
            'sale': {'id': 'V', 'soldAt': '2025-12-24T09:00:00Z'},
            'lines': [
              {'id': 'L', 'deliveredQuantity': 1, 'remaining': 2},
            ],
            'stockLevels': [
              {
                'productId': 'P',
                'size': 'AGE_6',
                'onHand': 9,
                'reserved': 2,
                'opened': true,
                'version': 2,
              },
            ],
          }),
          nowMs: now,
        );
        final shown = (await stock.levels('E1'))[key]!;
        expect((shown.onHand, shown.reserved), (9, 2));
        expect(
          (await db.query('boutique_sales')).single['sold_at'],
          '2025-12-24T09:00:00.000Z',
        );
      },
    );
  });
}
