import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_cart_store_impl.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_payer.dart';

import 'pos_fixtures.dart';

void main() {
  late CurrentUserContext user;
  late SecureBoutiqueCartStore store;

  final cart = BoutiqueCart(
    payMode: CartPayMode.francs,
    payer: const CartPayer(lastName: 'NDOMBO', phoneNumber: '+243810220145'),
    lines: [
      CartLine(
        key: 'k0',
        article: poloArticle,
        size: 'AGE_6',
        quantity: 2,
        beneficiary: danielStudent,
      ),
      CartLine(key: 'k1', article: poloArticle, declaredLevelId: 'lvl-7'),
    ],
  );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    user = CurrentUserContext()..set('u1', schoolId: 'E1');
    store = SecureBoutiqueCartStore(
      storage: const FlutterSecureStorage(),
      currentUser: user,
    );
  });

  Future<BoutiqueCart> read({String year = 'ay-1', bool withoutPolo = false}) =>
      store.read(
        academicYearId: year,
        articles: [if (!withoutPolo) poloArticle, journalArticle],
      );

  test('le panier se retrouve entier, le montant reçu excepté', () async {
    await store.write(cart.withReceived('CDF', 1000), academicYearId: 'ay-1');

    expect(await read(), cart);
  });

  test('un panier déjà vendu ne revient pas', () async {
    final asked = <List<String>>[];
    store = SecureBoutiqueCartStore(
      storage: const FlutterSecureStorage(),
      currentUser: user,
      alreadySold: (keys) async {
        asked.add(keys);
        return true;
      },
    );
    await store.write(cart, academicYearId: 'ay-1');

    expect((await read()).isEmpty, isTrue);
    expect(asked.single, ['k0', 'k1']);
  });

  test('ni pour une autre année, ni pour une autre école', () async {
    await store.write(cart, academicYearId: 'ay-1');

    expect((await read(year: 'ay-2')).isEmpty, isTrue);
    user.set('u1', schoolId: 'E2');
    expect((await read()).isEmpty, isTrue);
  });

  test('un article sorti du catalogue n\'est pas repris', () async {
    await store.write(cart, academicYearId: 'ay-1');

    expect((await read(withoutPolo: true)).isEmpty, isTrue);
  });

  test('un panier vidé ne revient pas', () async {
    await store.write(cart, academicYearId: 'ay-1');
    await store.write(cart.cleared(), academicYearId: 'ay-1');

    expect(await read(), const BoutiqueCart());
  });

  test('un contenu illisible est un panier vide', () async {
    FlutterSecureStorage.setMockInitialValues({
      'ui.boutique.cart.${user.ownerKey}': '{"year":"ay-1","lines":[3',
    });

    expect(await read(), const BoutiqueCart());
  });
}
