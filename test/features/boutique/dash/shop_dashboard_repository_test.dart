import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/boutique/data/dash/shop_dash_cache_dao.dart';
import 'package:school_app_flutter/features/boutique/data/dash/shop_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/boutique/data/dash/shop_sale_device_dao.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/sale_cancel_failure.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_stock_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/sale_status.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';
import 'shop_dash_demo.dart';

class _Dio extends Mock implements Dio {}

class _Net extends Mock implements ConnectivityService {}

class _Stock extends Mock implements BoutiqueStockRepository {}

void main() {
  late Database db;
  late _Dio dio;
  late _Net net;
  late _Stock stock;
  late ShopDashboardRepositoryImpl repo;

  Response<T> ok<T>(T data) => Response(
    requestOptions: RequestOptions(path: '/'),
    statusCode: 200,
    data: data,
  );
  DioException refused(int status, {String? detailCode}) => DioException(
    requestOptions: RequestOptions(path: '/'),
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: RequestOptions(path: '/'),
      statusCode: status,
      data: {'detailCode': ?detailCode},
    ),
  );
  final cut = DioException.connectionError(
    requestOptions: RequestOptions(path: '/'),
    reason: 'coupé',
  );

  void online(bool value) =>
      when(() => net.isOnline()).thenAnswer((_) async => value);
  void answer(Future<Response<dynamic>> Function() reply) => when(
    () => dio.get<dynamic>(
      any(),
      queryParameters: any(named: 'queryParameters'),
      options: any(named: 'options'),
    ),
  ).thenAnswer((_) => reply());
  void answerCancel(Future<Response<dynamic>> Function() reply) => when(
    () => dio.post<dynamic>(
      any(),
      data: any(named: 'data'),
      options: any(named: 'options'),
    ),
  ).thenAnswer((_) => reply());

  /// Ce que le serveur renvoie vraiment : des objets relus d'un JSON.
  Object? wire(Object? value) => jsonDecode(jsonEncode(value));

  setUpAll(() => registerFallbackValue(Options()));
  setUp(() async {
    db = await openFullOfflineDb();
    dio = _Dio();
    net = _Net();
    stock = _Stock();
    online(true);
    repo = ShopDashboardRepositoryImpl(
      dio: dio,
      extras: const {},
      cache: ShopDashCacheDao(db),
      device: ShopSaleDeviceDao(db),
      stock: stock,
      currentUser: CurrentUserContext()..set('u1', schoolId: 'E1'),
      connectivity: net,
      now: () => 1788600000000,
    );
  });
  tearDown(() => db.close());

  Future<void> localSale({int delivered = 1}) async {
    await db.insert('ref_boutique_articles', {
      'id': poloId,
      'school_id': 'E1',
      'academic_year_id': 'ay',
      'code': 'POLO',
      'label': 'Polo Lacoste',
      'family': 'UNIFORME',
      'pricing_mode': 'PRIX_UNIQUE',
      'unit_price_in_cents': 1500,
      'currency': 'USD',
      'product_id': 'P',
      'stock_tracked': 1,
      'size_scheme': 'AGE',
    });
    await db.insert('boutique_sales', {
      'id': saleId,
      'school_id': 'E1',
      'academic_year_id': 'ay',
      'sold_at': '2026-09-05T09:12:00.000Z',
      'sync_status': 'SYNCED',
    });
    await db.insert('boutique_sale_lines', {
      'id': 'L1',
      'sale_id': saleId,
      'article_id': poloId,
      'article_label': 'Polo Lacoste',
      'size': 'AGE_6',
      'quantity': 2,
      'delivered_quantity': delivered,
      'unit_price_in_cents': 1500,
      'line_total_in_cents': 3000,
      'currency': 'USD',
      'position': 0,
    });
  }

  group('chiffres', () {
    test('lus au serveur, devises séparées', () async {
      answer(() async => ok(wire(dashboardWire())));
      final d = (await repo.dashboard(
        'ay',
        ShopPeriod.month,
      )).getOrElse(() => throw StateError('échec'));
      expect(d.tiles.revenue.map((m) => m.currency), ['USD', 'CDF']);
      expect(d.tiles.saleCount, 74);
      expect(d.rhythm, hasLength(2));
      expect(d.fromCache, isFalse);
    });

    test('sans réseau : la photo de LA MÊME question, sinon rien', () async {
      answer(() async => ok(wire(dashboardWire())));
      await repo.dashboard('ay', ShopPeriod.month);
      online(false);
      final kept = await repo.dashboard('ay', ShopPeriod.month);
      expect(kept.getOrElse(() => throw StateError('')).fromCache, isTrue);
      final other = await repo.dashboard('ay', ShopPeriod.week);
      expect(other.fold((f) => f, (_) => null), isA<NetworkFailure>());
    });

    test('un refus du serveur ne se cache pas sous une photo', () async {
      answer(() async => ok(wire(dashboardWire())));
      await repo.dashboard('ay', ShopPeriod.month);
      answer(() async => throw refused(403));
      final read = await repo.dashboard('ay', ShopPeriod.month);
      expect(read.isLeft(), isTrue);
    });

    test('un chiffre manquant est une erreur, pas un zéro', () async {
      final broken = wire(dashboardWire())! as Map<String, dynamic>;
      (broken['tiles'] as Map).remove('saleCount');
      answer(() async => ok(broken));
      final read = await repo.dashboard('ay', ShopPeriod.month);
      expect(read.fold((f) => f, (_) => null), isA<ServerFailure>());
    });
  });

  test('journal : filtres et page partent tous au serveur', () async {
    answer(() async => ok(wire(journalWire())));
    final page = (await repo.journal(
      'ay',
      ShopDashWindow.days(
        ShopPeriod.month,
        DateTime(2026, 9, 4),
        DateTime(2026, 9, 4),
      ),
      const ShopJournalFilter(
        status: SaleStatus.toDeliver,
        query: ' moke ',
        currency: 'USD',
        overdue: true,
      ),
      page: 1,
      size: 25,
    )).getOrElse(() => throw StateError('échec'));
    expect(page.counts[SaleStatus.cancelled], 1);
    expect(page.rows.first, isA<ShopSaleRow>());
    final sent = verify(
      () => dio.get<dynamic>(
        AppConstants.shopSalesEndpoint,
        queryParameters: captureAny(named: 'queryParameters'),
        options: any(named: 'options'),
      ),
    ).captured.single;
    expect(sent, {
      'academicYearId': 'ay',
      'from': '2026-09-04',
      'to': '2026-09-04',
      'view': 'SALE',
      'status': 'TO_DELIVER',
      'currency': 'USD',
      'q': 'moke',
      'overdue': true,
      'page': 1,
      'size': 25,
    });
  });

  group('fiche', () {
    test('une remise encore en file n\'est pas reproposée', () async {
      await localSale(delivered: 2);
      answer(() async => ok(wire(saleWire())));
      final sheet = (await repo.sale(
        saleId,
      )).getOrElse(() => throw StateError('échec'));
      expect(sheet.lines.first.remaining, 0);
      expect(sheet.lines.first.deliverable, isFalse);
      expect(sheet.status, SaleStatus.delivered);
    });

    test('même une vente absente de l\'appareil ne se remet pas deux '
        'fois', () async {
      await db.insert('boutique_sale_deliveries', {
        'id': 'd1',
        'school_id': 'E1',
        'sale_id': saleId,
        'line_id': 'L1',
        'quantity': 1,
        'delivered_at': '2026-09-06T10:00:00Z',
        'created_at': 1,
      });
      answer(() async => ok(wire(saleWire())));
      final sheet = (await repo.sale(
        saleId,
      )).getOrElse(() => throw StateError('échec'));
      expect(sheet.lines.first.remaining, 0);
      expect(sheet.lines.first.deliverable, isFalse);
    });

    test('sans réseau : la vente de l\'appareil et son rayon', () async {
      await localSale();
      online(false);
      when(() => stock.levels()).thenAnswer(
        (_) async => const Right(
          BoutiqueStock({
            ('P', 'AGE_6'): StockLevel(
              productId: 'P',
              size: 'AGE_6',
              onHand: 3,
              reserved: 1,
              opened: true,
            ),
          }),
        ),
      );
      final sheet = (await repo.sale(
        saleId,
      )).getOrElse(() => throw StateError('échec'));
      expect(sheet.fromDevice, isTrue);
      expect(sheet.cancellable, isFalse);
      expect(sheet.lines.single.remaining, 1);
      expect(sheet.lines.single.deliverable, isTrue);
    });

    test('absente de l\'appareil et sans réseau : un échec réseau', () async {
      online(false);
      final read = await repo.sale(saleId);
      expect(read.fold((f) => f, (_) => null), isA<NetworkFailure>());
    });
  });

  group('annulation', () {
    test('se range sur l\'appareil, avec le stock revenu', () async {
      await localSale();
      answerCancel(() async => ok(wire(cancellationWire())));
      final done = await repo.cancel(
        saleId,
        SaleCancelReason.wrongArticle,
        null,
      );
      expect(done.isRight(), isTrue);
      final sale = (await db.query('boutique_sales')).single;
      expect(sale['cancellation_reason_code'], 'WRONG_ARTICLE');
      final level = (await db.query('boutique_stock_levels')).single;
      expect(level['on_hand'], 9);
    });

    test('refusée par la caisse close : la raison, rien d\'écrit', () async {
      await localSale();
      answerCancel(
        () async => throw refused(409, detailCode: 'CASH_DAY_ALREADY_CLOSED'),
      );
      final done = await repo.cancel(saleId, SaleCancelReason.duplicate, null);
      final failure = done.fold((f) => f, (_) => null);
      expect(
        (failure! as SaleCancelFailure).refusal,
        SaleCancelRefusal.cashDayClosed,
      );
      expect((await db.query('boutique_sales')).single['cancelled_at'], isNull);
    });

    test('réseau coupé : jamais annoncée comme faite', () async {
      await localSale();
      answerCancel(() async => throw cut);
      final done = await repo.cancel(saleId, SaleCancelReason.duplicate, null);
      expect(done.isLeft(), isTrue);
    });
  });

  test('un export qui n\'est pas un PDF est refusé', () async {
    when(
      () => dio.get<List<int>>(
        any(),
        queryParameters: any(named: 'queryParameters'),
        options: any(named: 'options'),
      ),
    ).thenAnswer((_) async => ok(utf8.encode('<html>portail</html>')));
    final file = await repo.export(
      'ay',
      ShopDashWindow.month,
      ShopJournalFilter.none,
      excel: false,
    );
    expect(file.isLeft(), isTrue);
  });
}
