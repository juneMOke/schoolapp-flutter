import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/exchange_rate_reader.dart';
import 'package:school_app_flutter/core/money/local/exchange_rate_dao.dart';
import 'package:school_app_flutter/core/money/local/exchange_rate_local_model.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_write_dao.dart';
import 'package:school_app_flutter/features/boutique/data/repositories/boutique_sale_repository_impl.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_sale_sync_models.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_payer.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../offline_full_db.dart';

class _MockDevice extends Mock implements DeviceIdentityService {}

class _SeqIds extends IdGenerator {
  _SeqIds() : super(const Uuid());
  int _i = 0;
  @override
  String newId() => 'id-${_i++}';
}

const _polo = BoutiqueArticle(
  id: 'art-polo',
  academicYearId: 'ay-1',
  code: 'POLO',
  label: 'Polo',
  family: ArticleFamily.uniforme,
  pricingMode: PricingMode.prixUnique,
  unitPriceInCents: 5000, // 50,00 $
  currency: 'USD',
);

const _payeur = CartPayer(
  lastName: 'Ndombo',
  middleName: 'Lelo',
  firstName: 'Willy',
  phoneNumber: '0810220145',
);

/// Ce que le tiroir a pris, à côté de ce qui a été vendu.
///
/// Le pendant boutique du guichet : la question « le client règle en quoi ? » se
/// pose par devise du panier, et ce que le comptoir a réellement encaissé est
/// écrit **avec** la vente, dans la même transaction. Sans quoi la caisse du
/// soir annoncerait des dollars sur une journée où le tiroir n'a vu que des
/// francs.
void main() {
  late Database db;
  late BoutiqueSaleWriteDao dao;
  late _MockDevice device;

  BoutiqueCart cart({bool francs = false, int? received, int? dollars}) =>
      BoutiqueCart(
        payer: _payeur,
        lines: const [CartLine(key: 'k0', article: _polo)],
        payMode: dollars != null
            ? CartPayMode.both
            : francs
            ? CartPayMode.francs
            : CartPayMode.dollars,
        dollarsCents: dollars,
        receivedCents: {'CDF': ?received},
      );

  BoutiqueSaleRepositoryImpl repo() => BoutiqueSaleRepositoryImpl(
    dao: dao,
    currentUser: CurrentUserContext()..set('u1', schoolId: 'E1'),
    ids: _SeqIds(),
    device: device,
    now: () => 1000,
    rates: ExchangeRateReader(
      dao: ExchangeRateDao(db),
      currentUser: CurrentUserContext()..set('u1', schoolId: 'E1'),
    ),
  );

  setUp(() async {
    db = await openFullOfflineDb();
    dao = BoutiqueSaleWriteDao(db);
    device = _MockDevice();
    when(() => device.getOrCreateDeviceId()).thenAnswer((_) async => 'dev-1');
    await ExchangeRateDao(db).replaceForSchool(const [
      ExchangeRateLocalModel(
        schoolId: 'E1',
        base: 'USD',
        quote: 'CDF',
        effectiveFrom: '2020-01-01T00:00:00Z',
        rateMicros: 2800000000, // 2 800 FC pour 1 $
      ),
    ], schoolId: 'E1');
  });

  tearDown(() async => db.close());

  Future<List<Map<String, Object?>>> tendersOf(String saleId) => db.query(
    'boutique_sale_tenders',
    where: 'sale_id = ?',
    whereArgs: [saleId],
  );

  Future<Map<String, dynamic>> pushedSale() async {
    final entry = (await db.query('outbox')).single;
    final payload =
        jsonDecode(entry['payload'] as String) as Map<String, dynamic>;
    return payload['sale'] as Map<String, dynamic>;
  }

  test(
    'sans choix de devise : identité, taux 1, et rien de plus à l’écran',
    () async {
      final recorded = await repo().recordSale(
        cart: cart(),
        academicYearId: 'ay-1',
        expectedDue: MoneyBag.from(const Money(5000, 'USD')),
      );
      final saleId = recorded.getOrElse(() => throw 'attendu Right').sale.id;

      final rows = await tendersOf(saleId);
      expect(rows, hasLength(1));
      expect(rows.single['amount_in_cents'], 5000);
      expect(rows.single['currency'], 'USD');
      expect(rows.single['pivot_currency'], 'USD');
      expect(rows.single['rate_micros'], ExchangeRate.scale);
    },
  );

  /// ⚠️ Le test voisin éprouve la table LOCALE ; celui-ci éprouve le FIL, et ce
  /// n'est pas la même promesse. Depuis le contrat du 2026-09-04, une vente qui
  /// ne déclare rien se voit écrire l'identité par le serveur, marquée
  /// `DERIVED` : un postulat indiscernable d'un constat, qui vaut une ligne
  /// d'arbitrage `TENDER_UNDECLARED` partout où l'école publie un taux de
  /// guichet. Déclarer l'identité est ce qui transforme la ligne en observation.
  test('l\'identité part sur le FIL — se taire la ferait écrire au serveur, '
      'et elle ne vaudrait plus constat', () async {
    await repo().recordSale(
      cart: cart(),
      academicYearId: 'ay-1',
      expectedDue: MoneyBag.from(const Money(5000, 'USD')),
    );

    final sale = await pushedSale();
    final tender = (sale['tenders'] as List).single as Map<String, dynamic>;

    expect(tender['amountInCents'], 5000);
    expect(tender['currency'], 'USD');
    expect(tender['pivotCurrency'], 'USD');
    expect(tender['rate'], closeTo(1, 1e-9));
  });

  test(
    'réglé en francs : le tiroir garde des FRANCS, la vente reste en dollars',
    () async {
      final recorded = await repo().recordSale(
        cart: cart(francs: true),
        academicYearId: 'ay-1',
        expectedDue: MoneyBag.from(const Money(14000000, 'CDF')),
      );
      final saleId = recorded.getOrElse(() => throw 'attendu Right').sale.id;

      final rows = await tendersOf(saleId);
      expect(rows.single['currency'], 'CDF');
      expect(rows.single['amount_in_cents'], 14000000); // 140 000 FC
      expect(rows.single['pivot_currency'], 'USD');
      expect(rows.single['rate_micros'], 2800000000);

      // La vente, elle, ne change pas d'unité : elle vaut toujours 50,00 $.
      final sale = await pushedSale();
      expect((sale['amounts'] as List).single, {
        'amountInCents': 5000,
        'currency': 'USD',
      });
    },
  );

  test('le fil porte le taux en DÉCIMAL, jamais en micro-unités', () async {
    await repo().recordSale(
      cart: cart(francs: true),
      academicYearId: 'ay-1',
      expectedDue: MoneyBag.from(const Money(14000000, 'CDF')),
    );

    final tender = ((await pushedSale())['tenders'] as List).single;
    expect(tender, {
      'amountInCents': 14000000,
      'currency': 'CDF',
      'rate': 2800.0,
      'pivotCurrency': 'USD',
      'roundingInCents': 0,
    });
  });

  test(
    'un billet posé au-dessus du dû : le tiroir garde le dû, l’excédent repart',
    () async {
      // 150 000 FC posés pour 140 000 dus (50,00 \$ à 2 800). Le tiroir garde
      // 140 000 : la monnaie rendue n'est pas de la recette.
      final recorded = await repo().recordSale(
        cart: cart(francs: true, received: 15000000),
        academicYearId: 'ay-1',
        expectedDue: MoneyBag.from(const Money(14000000, 'CDF')),
      );
      final saleId = recorded.getOrElse(() => throw 'attendu Right').sale.id;

      final rows = await tendersOf(saleId);
      expect(rows.single['amount_in_cents'], 14000000);
    },
  );

  test('un billet posé EN DESSOUS du dû : rien ne se vend', () async {
    // Une vente est comptant intégral : aucune colonne de reste ne l'attend.
    final recorded = await repo().recordSale(
      cart: cart(francs: true, received: 13900000),
      academicYearId: 'ay-1',
      expectedDue: MoneyBag.from(const Money(14000000, 'CDF')),
    );

    expect(recorded.isLeft(), isTrue);
    expect(await db.query('boutique_sales'), isEmpty);
  });

  test('20 \$ donnés, le reste en francs : deux lignes au tiroir', () async {
    final recorded = await repo().recordSale(
      cart: cart(dollars: 2000),
      academicYearId: 'ay-1',
      // 30,00 \$ à 2 800 : 84 000 FC.
      expectedDue: MoneyBag.of(const [
        Money(2000, 'USD'),
        Money(8400000, 'CDF'),
      ]),
    );
    final saleId = recorded.getOrElse(() => throw 'attendu Right').sale.id;

    expect(
      {
        for (final row in await tendersOf(saleId))
          (row['currency'], row['pivot_currency']): row['amount_in_cents'],
      },
      {('USD', 'USD'): 2000, ('CDF', 'USD'): 8400000},
    );
    final sale = await pushedSale();
    expect(sale['tenders'], hasLength(2));
    expect((sale['amounts'] as List).single, {
      'amountInCents': 5000,
      'currency': 'USD',
    });
  });

  test('un prix en francs payé en dollars : la monnaie part avec', () async {
    const cahier = BoutiqueArticle(
      id: 'art-cahier',
      academicYearId: 'ay-1',
      code: 'CAH',
      label: 'Cahier',
      family: ArticleFamily.fournitures,
      pricingMode: PricingMode.prixUnique,
      unitPriceInCents: 500000,
      currency: 'CDF',
    );
    Future<bool> sell(int change) async => (await repo().recordSale(
      cart: const BoutiqueCart(
        lines: [CartLine(key: 'k0', article: cahier)],
        francsInDollars: true,
      ),
      academicYearId: 'ay-1',
      expectedDue: MoneyBag.from(const Money(200, 'USD')),
      expectedFrancChangeCents: change,
    )).isRight();

    // À 2 800, 2 \$ valent 5 600 FC : 600 FC à rendre, 500 rendus.
    expect(await sell(0), isFalse, reason: 'la monnaie affichée a changé');
    expect(await sell(50000), isTrue);

    final sale = (await db.query('boutique_sales')).single;
    expect(sale['change_given_in_cents'], 50000);
    final row = (await tendersOf(sale['id'] as String)).single;
    expect((row['amount_in_cents'], row['currency']), (200, 'USD'));
    expect(row['rate_text'], '0.000357142857');

    final wire = await pushedSale();
    expect(wire['changeGiven'], [
      {'amountInCents': 50000, 'currency': 'CDF'},
    ]);
    expect((wire['tenders'] as List).single, {
      'amountInCents': 200,
      'currency': 'USD',
      'rate': '0.000357142857',
      'pivotCurrency': 'CDF',
      'roundingInCents': 10000,
    });
    final frozen = BoutiqueSaleInput.fromJson(wire);
    expect(frozen.toJson(), wire, reason: 'relu de la file, renvoyé tel quel');
  });

  test('sans taux du jour, une vente en francs est refusée (Q4)', () async {
    await db.delete('ref_exchange_rates');

    final recorded = await repo().recordSale(
      cart: cart(francs: true),
      academicYearId: 'ay-1',
      expectedDue: MoneyBag.from(const Money(14000000, 'CDF')),
    );

    expect(recorded.isLeft(), isTrue);
    expect(await db.query('boutique_sales'), isEmpty);
  });

  test('la vente et ses lignes d’encaissement sont écrites ensemble', () async {
    final recorded = await repo().recordSale(
      cart: cart(francs: true),
      academicYearId: 'ay-1',
      expectedDue: MoneyBag.from(const Money(14000000, 'CDF')),
    );
    final saleId = recorded.getOrElse(() => throw 'attendu Right').sale.id;

    expect(await db.query('boutique_sales'), hasLength(1));
    expect(await tendersOf(saleId), hasLength(1));
    expect(
      await db.query('outbox'),
      hasLength(1),
      reason: 'une vente, une maille d’outbox — jamais deux',
    );
  });
}
