import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_blocker.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_payer.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_checkout.dart';

BoutiqueArticle _polo({String currency = 'USD'}) => BoutiqueArticle(
  id: 'art-polo',
  academicYearId: 'ay-1',
  code: 'POLO',
  label: 'Polo Lacoste',
  family: ArticleFamily.uniforme,
  pricingMode: PricingMode.prixParNiveau,
  levelPrices: const {'primaire': 1000, 'humanites': 1500},
  currency: currency,
);

BoutiqueArticle _ecusson({
  String currency = 'USD',
  String id = 'art-ecu',
  int price = 1000,
}) => BoutiqueArticle(
  id: id,
  academicYearId: 'ay-1',
  code: 'ECUS',
  label: 'Écusson brodé',
  family: ArticleFamily.uniforme,
  pricingMode: PricingMode.prixUnique,
  unitPriceInCents: price,
  currency: currency,
);

const _david = CartBeneficiary(
  studentId: 'elv-1',
  fullName: 'David Mwepu',
  schoolLevelId: 'humanites',
  classroomLabel: '1ère HUM',
);

/// Payeur complet — pour n'observer que le blocage qu'on teste.
const _payeurComplet = CartPayer(
  lastName: 'Ndombo',
  middleName: 'Lelo',
  firstName: 'Willy',
  phoneNumber: '+243810220145',
);

int _n = 0;
String _key() => 'k${_n++}';

BoutiqueCart _with(
  BoutiqueArticle article, {
  BoutiqueCart cart = const BoutiqueCart(),
  String? size,
  int quantity = 1,
  CartBeneficiary? student,
}) => cart.add(
  article,
  quantities: {size: quantity},
  beneficiary: student,
  keyOf: _key,
);

List<CartBlockerKind> _blockers(BoutiqueCart cart, {ExchangeRate? rate}) => [
  for (final blocker in CartCheckout.of(cart, usdToCdf: rate).blockers)
    blocker.kind,
];

final _rate = ExchangeRate(
  base: 'USD',
  quote: 'CDF',
  effectiveFrom: DateTime.utc(2026),
  rateMicros: 2850000000,
);

void main() {
  setUp(() => _n = 0);

  group('ajouter un article (R4)', () {
    test('une ligne identique absorbe la quantité', () {
      final cart = _with(_ecusson(), cart: _with(_ecusson()), quantity: 2);

      expect(cart.lines.single.quantity, 3);
    });

    test('un autre élève ou une autre taille fait une autre ligne', () {
      var cart = _with(_polo(), size: 'AGE_6');
      cart = _with(_polo(), cart: cart, size: 'AGE_6', student: _david);
      cart = _with(_polo(), cart: cart, size: 'AGE_8');

      expect(cart.lines, hasLength(3));
      expect(cart.quantityOfArticle('art-polo'), 3);
      expect(cart.quantityOfSize('art-polo', 'AGE_6'), 2);
    });

    test('une quantité nulle n\'ajoute rien', () {
      expect(_with(_ecusson(), quantity: 0).isEmpty, isTrue);
    });
  });

  group('élève ou niveau', () {
    test('l\'élève efface le niveau choisi à la main', () {
      final cart = _with(
        _polo(),
      ).setDeclaredLevel('k0', 'primaire').setBeneficiary('k0', _david);

      expect(cart.lines.single.declaredLevelId, isNull);
      expect(cart.lines.single.unitPriceInCents, 1500);
      expect(
        cart.setDeclaredLevel('k0', 'primaire').lines.single.unitPriceInCents,
        1500,
      );
    });

    test('retirer l\'élève fait réclamer un niveau', () {
      final cart = _with(_polo(), student: _david).clearBeneficiary('k0');

      expect(cart.unresolvedLines, 1);
      expect(_blockers(cart), [CartBlockerKind.linesWithoutLevel]);
    });
  });

  test('descendre sous 1 retire la ligne (I4)', () {
    expect(_with(_ecusson()).setQuantity('k0', 0).isEmpty, isTrue);
  });

  group('blocages (R11)', () {
    test('un panier vide se dit seul', () {
      expect(_blockers(const BoutiqueCart()), [CartBlockerKind.emptyCart]);
    });

    test('le payeur est facultatif, un numéro entamé ne l\'est plus', () {
      final cart = _with(_ecusson());

      expect(_blockers(cart), isEmpty);
      expect(_blockers(cart.withPayer(_payeurComplet)), isEmpty);
      expect(_blockers(cart.withPayer(const CartPayer(phoneNumber: '0810'))), [
        CartBlockerKind.incompletePhone,
      ]);
    });

    test('un montant reçu insuffisant bloque, l\'absent non', () {
      final cart = _with(_ecusson());

      expect(_blockers(cart.withReceived('USD', 900)), [
        CartBlockerKind.insufficientCash,
      ]);
      final paid = CartCheckout.of(cart.withReceived('USD', 1500));
      expect(paid.canCollect, isTrue);
      expect(paid.change, MoneyBag.from(const Money(500, 'USD')));
    });

    test('des francs sans taux du jour bloquent (Q4)', () {
      final cart = _with(_ecusson()).withPayMode(CartPayMode.francs);

      expect(_blockers(cart), [CartBlockerKind.missingRate]);
      expect(_blockers(cart, rate: _rate), isEmpty);
    });
  });

  group('francs', () {
    test('15 \$ à 2 850 : 43 000 FC, arrondis une fois', () {
      final cart = _with(
        _polo(),
        student: _david,
      ).withPayMode(CartPayMode.francs);

      expect(
        CartCheckout.of(cart, usdToCdf: _rate).due,
        MoneyBag.from(const Money(4300000, 'CDF')),
      );
    });

    test('un article en francs se paie en francs, le reste en dollars', () {
      final cart = _with(
        _ecusson(currency: 'CDF', id: 'art-fc'),
        cart: _with(_ecusson()),
      );
      final checkout = CartCheckout.of(cart);

      expect(
        checkout.due,
        MoneyBag.of(const [Money(1000, 'USD'), Money(1000, 'CDF')]),
      );
      expect(checkout.receivable, ['USD', 'CDF']);
      expect(checkout.canCollect, isTrue);
    });
  });

  group('un prix en francs payé en dollars', () {
    final cart = _with(
      _ecusson(currency: 'CDF', id: 'art-fc', price: 500000),
    ).withFrancsInDollars(true);

    test('5 000 FC à 2 850 : 2 \$ reçus, 500 FC rendus', () {
      final checkout = CartCheckout.of(cart, usdToCdf: _rate);
      final tender = checkout.settlement!.tenders.single;

      expect(checkout.due, MoneyBag.from(const Money(200, 'USD')));
      expect(checkout.change, MoneyBag.from(const Money(50000, 'CDF')));
      expect(tender.rateText, '0.000350877193');
      expect((tender.pivotCurrency, tender.roundingInCents), ('CDF', 20000));
    });

    test('un billet plus gros : les dollars en trop, et les francs', () {
      final checkout = CartCheckout.of(
        cart.withReceived('USD', 500),
        usdToCdf: _rate,
      );

      expect(
        checkout.change,
        MoneyBag.of(const [Money(300, 'USD'), Money(50000, 'CDF')]),
      );
    });

    test('sans taux du jour, rien ne s\'encaisse', () {
      expect(_blockers(cart), [CartBlockerKind.missingRate]);
    });

    test('avec un prix en dollars, les dollars s\'ajoutent', () {
      final both = _with(_ecusson(), cart: cart);

      expect(
        CartCheckout.of(both, usdToCdf: _rate).due,
        MoneyBag.from(const Money(1200, 'USD')),
      );
    });
  });

  group('les deux monnaies', () {
    final split = _with(
      _polo(),
      student: _david,
    ).withPayMode(CartPayMode.both).withPayer(_payeurComplet);

    test('10 \$ donnés sur 15 : le reste en francs, la monnaie en francs', () {
      final checkout = CartCheckout.of(
        split.withDollars(1000).withReceived('CDF', 2000000),
        usdToCdf: _rate,
      );

      expect(
        checkout.due,
        MoneyBag.of(const [Money(1000, 'USD'), Money(1450000, 'CDF')]),
      );
      expect(checkout.receivable, ['CDF']);
      expect(checkout.change, MoneyBag.from(const Money(550000, 'CDF')));
      expect(checkout.canCollect, isTrue);
    });

    test('sans part en dollars, ou avec trop, rien ne s\'encaisse', () {
      expect(_blockers(split, rate: _rate), [CartBlockerKind.missingDollars]);
      expect(_blockers(split.withDollars(1500), rate: _rate), [
        CartBlockerKind.dollarsCoverAll,
      ]);
      expect(_blockers(split.withDollars(1000)), [CartBlockerKind.missingRate]);
    });

    test('la vente suivante ne se partage pas d\'office', () {
      expect(split.withDollars(1000).cleared().payMode, CartPayMode.dollars);
      expect(split.withDollars(1000).cleared().dollarsCents, isNull);
    });
  });

  group('payeur', () {
    test('la clé de rapprochement est les 9 derniers chiffres', () {
      const formats = [
        '0810220145',
        '+243 810 220 145',
        '243810220145',
        '+243-810-220-145',
      ];

      final keys = {
        for (final phone in formats) CartPayer(phoneNumber: phone).matchKey,
      };

      expect(keys, hasLength(1), reason: 'un numéro = un payeur');
      expect(keys.single, '810220145');
    });

    test('sous le seuil : aucune clé, donc aucune recherche', () {
      // On ne juge pas un numéro à moitié tapé.
      expect(const CartPayer(phoneNumber: '08102').matchKey, isNull);
    });

    test('le badge « connu » tombe dès que le numéro change', () {
      const connu = CartPayer(
        lastName: 'Ndombo',
        phoneNumber: '+243810220145',
        knownFromDirectory: true,
      );

      final modifie = connu.copyWith(phoneNumber: '+243810220146');

      expect(modifie.knownFromDirectory, isFalse);
    });

    test('corriger l\'orthographe ne casse PAS le rattachement', () {
      // La clé reste le numéro : les champs restent éditables après « Utiliser ».
      const connu = CartPayer(
        lastName: 'Ndombo',
        phoneNumber: '+243810220145',
        knownFromDirectory: true,
      );

      final corrige = connu.copyWith(lastName: 'Ndombu');

      expect(corrige.knownFromDirectory, isTrue);
    });
  });

  test('vider le panier emporte le payeur et garde la devise', () {
    final cart = _with(
      _ecusson(),
    ).withPayer(_payeurComplet).withPayMode(CartPayMode.francs).cleared();

    expect(cart.isEmpty, isTrue);
    expect(cart.payer, const CartPayer());
    expect(cart.payMode, CartPayMode.francs);
  });
}
