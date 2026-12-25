import 'package:dartz/dartz.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/exchange_rate_reader.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_local_models.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_catalog.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_payer.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/recorded_sale.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_cart_store.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/boutique_stock_use_cases.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/find_boutique_payer_use_case.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/get_boutique_catalog_use_case.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/record_boutique_sale_use_case.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';
import 'package:uuid/uuid.dart';

import 'pos_fixtures.dart';

class _MockCatalog extends Mock implements GetBoutiqueCatalogUseCase {}

class _MockStock extends Mock implements GetBoutiqueStockUseCase {}

class _MockFindPayer extends Mock implements FindBoutiquePayerUseCase {}

class _MockRecord extends Mock implements RecordBoutiqueSaleUseCase {}

class _MockRates extends Mock implements ExchangeRateReader {}

class MemoryCartStore implements BoutiqueCartStore {
  BoutiqueCart saved = const BoutiqueCart();

  @override
  Future<BoutiqueCart> read({
    required String academicYearId,
    required List<BoutiqueArticle> articles,
  }) async => saved;

  @override
  Future<void> write(
    BoutiqueCart cart, {
    required String academicYearId,
  }) async => saved = cart;
}

void registerPosFallbacks() {
  registerFallbackValue(const BoutiqueCart());
  registerFallbackValue(MoneyBag.empty);
}

/// La vente que rend l'enregistrement simulé.
RecordedSale posSale({String? number, int delivered = 1}) => RecordedSale(
  sale: BoutiqueSaleLocalModel(
    id: 'aaaabbbb-cccc-dddd-eeee-ffff00001111',
    schoolId: 'E1',
    academicYearId: 'ay-1',
    soldAt: '2026-09-05T00:36:00Z',
    receiptNumber: number,
    syncStatus: 'PENDING_SYNC',
    updatedAt: 0,
  ),
  lines: [
    BoutiqueSaleLineLocalModel(
      id: 'l1',
      saleId: 'aaaabbbb-cccc-dddd-eeee-ffff00001111',
      articleId: 'journal',
      articleLabel: 'Journal de classe',
      quantity: 1,
      unitPriceInCents: 500,
      lineTotalInCents: 500,
      currency: 'USD',
      deliveredQuantity: delivered,
    ),
  ],
);

/// La caisse et ses dépendances simulées : catalogue de la maquette, stock avec
/// une taille en rupture, taux à 2 850.
class PosHarness {
  final catalog = _MockCatalog();
  final stock = _MockStock();
  final findPayer = _MockFindPayer();
  final record = _MockRecord();
  final rates = _MockRates();
  final store = MemoryCartStore();
  int _ids = 0;

  PosHarness() {
    catalogIs(posArticles);
    when(() => stock()).thenAnswer(
      (_) async => Right(
        BoutiqueStock({
          for (final (product, size, onHand) in [
            for (final (i, size) in poloArticle.sizeScheme.sizes.indexed)
              ('prod-polo', size, const [0, 1, 11, 6, 15, 13, 4][i]),
            for (final size in poloArticle.sizeScheme.sizes)
              ('prod-chemise', size, 8),
            ('prod-journal', null, 28),
          ])
            (product, size): StockLevel(
              productId: product,
              size: size,
              onHand: onHand,
              opened: true,
            ),
        }),
      ),
    );
    when(() => rates.forCurrentSchool()).thenAnswer(
      (_) async => [
        ExchangeRate(
          base: 'USD',
          quote: 'CDF',
          effectiveFrom: DateTime.utc(2020),
          rateMicros: 2850000000,
        ),
      ],
    );
    when(() => findPayer(any())).thenAnswer(
      (_) async => const BoutiquePayer(
        lastName: 'NDOMBO',
        phoneNumber: '+243810220145',
        saleCount: 3,
      ),
    );
    saleWaits(Future.value());
  }

  void catalogIs(List<BoutiqueArticle> articles) =>
      when(() => catalog(any())).thenAnswer(
        (_) async =>
            Right(BoutiqueCatalog(articles: articles, withheld: false)),
      );

  void saleWaits(Future<void> until) => _sale(() async {
    await until;
    return Right(posSale());
  });

  void saleFails(Failure failure) => _sale(() async => Left(failure));

  void _sale(Future<Either<Failure, RecordedSale>> Function() answer) => when(
    () => record(
      cart: any(named: 'cart'),
      academicYearId: any(named: 'academicYearId'),
      expectedDue: any(named: 'expectedDue'),
      expectedFrancChangeCents: any(named: 'expectedFrancChangeCents'),
      cashierName: any(named: 'cashierName'),
    ),
  ).thenAnswer((_) => answer());

  PosCubit cubit() => PosCubit(
    catalog: catalog,
    stock: stock,
    findPayer: findPayer,
    record: record,
    rates: rates,
    store: store,
    ids: _Ids(() => 'k${_ids++}'),
  );
}

class _Ids extends IdGenerator {
  final String Function() _next;

  _Ids(this._next) : super(const Uuid());

  @override
  String newId() => _next();
}
