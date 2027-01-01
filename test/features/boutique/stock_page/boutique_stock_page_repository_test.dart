import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_catalog_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_stock_dao.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/boutique_stock_page_api.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/boutique_stock_page_repository_impl.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/local_stock_gesture_dao.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/stock_supplier_store.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_write.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/catalog_carry_over.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/price_change.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_movement.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

/// Un serveur de papier : la requête reçue, la réponse posée.
class _Server implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  late Object? Function(RequestOptions request) answer;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) => throw UnimplementedError();

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _json(
  String id,
  String label, {
  int price = 1000,
  bool active = true,
}) => {
  'id': id,
  'academicYearId': 'ay',
  'code': id,
  'label': label,
  'family': 'UNIFORME',
  'pricingMode': 'PRIX_UNIQUE',
  'unitPriceInCents': price,
  'levelPrices': null,
  'currency': 'USD',
  'productId': 'P$id',
  'active': active,
  'stockTracked': true,
  'sizeScheme': 'LETTER',
  'alertThreshold': 3,
};

const _write = ArticleWrite(
  academicYearId: 'ay',
  label: 'Polo',
  family: ArticleFamily.uniforme,
  pricingMode: PricingMode.prixUnique,
  unitPriceInCents: 1200,
  currency: 'USD',
  stockTracked: true,
  sizeScheme: SizeScheme.letter,
  alertThreshold: 3,
);

void main() {
  late Database db;
  late _Server server;
  late BoutiqueStockPageRepositoryImpl repo;
  late List<String>? permissions;

  setUp(() async {
    db = await openFullOfflineDb();
    server = _Server();
    permissions = ['boutique.catalog.read'];
    final dio = Dio(BaseOptions(baseUrl: 'http://t'))
      ..httpClientAdapter = server
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            server.requests.add(options);
            final answer = server.answer(options);
            if (answer is DioException) return handler.reject(answer);
            handler.resolve(Response(requestOptions: options, data: answer));
          },
        ),
      );
    final user = CurrentUserContext()..set('u', schoolId: 'E1');
    final storage = _Storage();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => '["Ancien"]');
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    repo = BoutiqueStockPageRepositoryImpl(
      catalog: BoutiqueCatalogDao(db),
      stock: BoutiqueStockDao(db),
      gestures: LocalStockGestureDao(db),
      api: BoutiqueStockPageApi(dio, const {}),
      supplierStore: StockSupplierStore(storage, user),
      currentUser: user,
      permissions: () => permissions,
    );
  });
  tearDown(() => db.close());

  DioException refusal(
    RequestOptions r,
    int status,
    Map<String, dynamic> body,
  ) => DioException(
    requestOptions: r,
    response: Response(requestOptions: r, statusCode: status, data: body),
    error: const ConflictFailure('conflit'),
  );

  Future<StockShelf> shelf() async =>
      (await repo.shelf('ay')).getOrElse(() => throw StateError('illisible'));

  Future<void> gesture(
    String id, {
    required String status,
    required int at,
    String kind = 'RECEPTION',
    String supplier = 'Papyrus',
  }) async {
    final columns = await db.rawQuery(
      'PRAGMA table_info(boutique_stock_gestures)',
    );
    final row = <String, Object?>{
      for (final c in columns)
        if (c['notnull'] == 1 && c['dflt_value'] == null)
          c['name'] as String: (c['type'] as String).startsWith('INT')
              ? at
              : '',
      'id': id,
      'school_id': 'E1',
      'kind': kind,
      'article_id': 'A',
      'product_id': 'PA',
      'article_label': 'Polo',
      'supplier': supplier,
      'sizes_json': '[{"size":"S","quantity":4}]',
      'recorded_at': '2026-09-05T08:00:00Z',
      'sync_status': status,
      'created_at': at,
    };
    await db.insert('boutique_stock_gestures', row);
  }

  test('créer : le corps du contrat, et l\'article lisible aussitôt', () async {
    server.answer = (_) => _json('A', 'Polo', price: 1200);
    expect((await repo.saveArticle(_write)).getOrElse(() => ''), 'A');
    final body = server.requests.single.data as Map<String, dynamic>;
    expect(server.requests.single.method, 'POST');
    expect(body.containsKey('code'), isFalse);
    expect(body.containsKey('levelPrices'), isFalse);
    expect(body['unitPriceInCents'], 1200);
    expect(body['sizeScheme'], 'LETTER');
    expect((await shelf()).articles.single.unitPriceInCents, 1200);
  });

  test('après un envoi sans réponse : l\'article retrouvé est mis à jour, '
      'jamais doublé', () async {
    server.answer = (r) => r.method == 'GET'
        ? [_json('A', 'polo')]
        : _json('A', 'Polo', price: 1200);
    final id = await repo.saveArticle(_write, verifyFirst: true);
    expect(id.getOrElse(() => ''), 'A');
    expect(server.requests.map((r) => r.method), ['GET', 'PUT']);
    expect((await shelf()).articles, hasLength(1));
  });

  test('retirer : l\'article reste, hors vente', () async {
    server.answer = (_) => _json('A', 'Polo');
    await repo.saveArticle(_write);
    server.answer = (_) => null;
    final done = await repo.retire(academicYearId: 'ay', articleId: 'A');
    expect(done.isRight(), isTrue);
    expect((await shelf()).articles.single.active, isFalse);
  });

  test('PRICE_CHANGED : les cases dépassées, et le catalogue à jour', () async {
    server.answer = (r) => r.method == 'GET'
        ? [_json('A', 'Polo', price: 900)]
        : refusal(r, 409, {
            'detailCode': 'PRICE_CHANGED',
            'details': {
              'cells': [
                {
                  'articleId': 'A',
                  'schoolLevelId': null,
                  'currentPriceInCents': 900,
                },
              ],
            },
          });
    final result = await repo.savePrices(
      academicYearId: 'ay',
      changes: const [
        PriceChange(
          cell: ('A', null),
          expectedInCents: 1000,
          priceInCents: 1100,
        ),
      ],
    );
    final failure = result.fold((f) => f, (_) => null);
    expect(failure, isA<PricesChangedFailure>());
    expect((failure! as PricesChangedFailure).current, {('A', null): 900});
    expect((server.requests.first.data as Map)['changes'], [
      {
        'articleId': 'A',
        'schoolLevelId': null,
        'expectedPriceInCents': 1000,
        'priceInCents': 1100,
      },
    ]);
    expect((await shelf()).articles.single.unitPriceInCents, 900);
  });

  test('un autre 409 reste un conflit', () async {
    server.answer = (r) => refusal(r, 409, {'message': 'non'});
    final result = await repo.savePrices(
      academicYearId: 'ay',
      changes: const [],
    );
    expect(result.fold((f) => f, (_) => null), isA<ConflictFailure>());
    expect(
      result.fold((f) => f, (_) => null),
      isNot(isA<PricesChangedFailure>()),
    );
  });

  test('reprise : copiés, laissés avec leur raison, prix à saisir', () async {
    server.answer = (_) => <String, dynamic>{
      'copied': [_json('B', 'Chemise')],
      'skipped': [
        {'articleId': 'x', 'code': 'POLO', 'reason': 'CODE_TAKEN'},
      ],
      'unmatchedLevels': [
        {'articleId': 'B', 'schoolLevelId': 'l'},
      ],
    };
    final result = await repo.carryOver(
      fromAcademicYearId: 'old',
      toAcademicYearId: 'ay',
    );
    expect(
      result.getOrElse(() => throw StateError('refus')),
      const CatalogCarryOver(
        copied: 1,
        skipped: [('POLO', CarrySkipReason.codeTaken)],
        missingPrices: 1,
      ),
    );
    expect((await shelf()).articles.single.label, 'Chemise');
  });

  test('mouvements : un genre inconnu se lit sans détail', () async {
    server.answer = (_) => {
      'totalElements': 2,
      'page': 0,
      'items': [
        {
          'id': '1',
          'kind': 'INVENTORY',
          'occurredAt': '2026-08-30T16:00:00Z',
          'articleId': 'A',
          'label': 'Polo',
          'sizeScheme': 'AGE',
          'delta': -2,
          'sizes': [
            {'size': 'AGE_4', 'delta': -2, 'expected': 4, 'counted': 2},
          ],
        },
        {'id': '2', 'kind': 'FUTUR', 'occurredAt': '2026-08-30T15:00:00Z'},
      ],
    };
    final page = (await repo.movements(
      academicYearId: 'ay',
      page: 0,
    )).getOrElse(() => throw StateError('refus'));
    expect(page.items.first.sizes.single.counted, 2);
    expect(page.items.last.kind, StockMovementKind.unknown);
  });

  test(
    'gestes locaux : en attente et refusés, sauf refus déjà refait',
    () async {
      await gesture('g1', status: 'SYNC_ERROR', at: 1);
      await gesture('g2', status: 'PENDING_SYNC', at: 2);
      expect((await shelf()).gestures.map((g) => (g.id, g.refused)), [
        ('g2', false),
        ('g1', true),
      ]);
      await gesture('g3', status: 'SYNCED', at: 3, kind: 'INVENTORY');
      expect((await shelf()).gestures, hasLength(2));
      await gesture('g4', status: 'SYNCED', at: 4);
      expect((await shelf()).gestures.map((g) => g.id), ['g2']);
    },
  );

  test('fournisseurs : ceux du poste d\'abord, sans doublon ; hors ligne, les '
      'derniers connus', () async {
    await gesture('g1', status: 'PENDING_SYNC', at: 1, supplier: 'papyrus');
    server.answer = (_) => <dynamic>['Papyrus', 'Atelier'];
    expect(await repo.suppliers(), ['papyrus', 'Atelier']);
    server.answer = (r) => DioException(requestOptions: r);
    expect(await repo.suppliers(), ['papyrus', 'Ancien']);
  });

  test('sans le droit de lire le catalogue : refus, pas « vide »', () async {
    permissions = const [];
    final result = await repo.shelf('ay');
    expect(result.fold((f) => f, (_) => null), isA<UnauthorizedFailure>());
  });
}
