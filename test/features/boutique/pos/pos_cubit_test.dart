import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_payer.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';

import 'pos_fixtures.dart';
import 'pos_harness.dart';

void main() {
  late PosHarness pos;

  setUpAll(registerPosFallbacks);
  setUp(() => pos = PosHarness());

  test('le panier laissé là se retrouve à l\'ouverture', () async {
    pos.store.saved = const BoutiqueCart().add(
      journalArticle,
      quantities: const {null: 2},
      keyOf: () => 'k0',
    );
    final cubit = pos.cubit();
    await cubit.open('ay-1');

    expect(cubit.state.status, PosStatus.ready);
    expect(cubit.state.cart.articleCount, 2);
  });

  test('une relecture change les prix et garde le panier', () async {
    final cubit = pos.cubit();
    await cubit.open('ay-1');
    cubit.add(journalArticle, quantities: const {null: 1});
    pos.catalogIs([
      posArticle(
        'journal',
        'Journal de classe',
        journalArticle.family!,
        price: 700,
      ),
    ]);
    await cubit.refresh();

    expect(cubit.state.checkout.due, MoneyBag.from(const Money(700, 'USD')));
  });

  test('une relecture ratée ne ferme pas une caisse ouverte', () async {
    final cubit = pos.cubit();
    await cubit.open('ay-1');
    when(
      () => pos.catalog(any()),
    ).thenAnswer((_) async => const Left(StorageFailure('x')));
    await cubit.refresh();

    expect(cubit.state.status, PosStatus.ready);
  });

  test('famille et recherche filtrent, code compris', () async {
    final cubit = pos.cubit();
    await cubit.open('ay-1');
    cubit.search('ecusson');
    expect(cubit.state.visible.single.id, 'ecusson');
    cubit.search('');
    cubit.showFamily(poloArticle.family);
    expect(cubit.state.visible, hasLength(3));
    cubit.showFamily(null);
    expect(cubit.state.visible, hasLength(posArticles.length));
  });

  test('l\'ajout marque les lignes touchées et range le panier', () async {
    final cubit = pos.cubit();
    await cubit.open('ay-1');
    cubit.add(poloArticle, quantities: const {'AGE_6': 1, 'AGE_8': 1});

    expect(cubit.state.freshLines, hasLength(2));
    expect(cubit.state.additions, 1);
    expect(pos.store.saved.articleCount, 2);
  });

  test('vendue une fois malgré deux appuis, puis le panier se vide', () async {
    final answer = Completer<void>();
    pos.saleWaits(answer.future);
    final cubit = pos.cubit();
    await cubit.open('ay-1');
    cubit.add(journalArticle, quantities: const {null: 1});
    cubit.setReceived('USD', 2000);

    final first = cubit.collect();
    final second = cubit.collect();
    answer.complete();
    await Future.wait([first, second]);

    verify(
      () => pos.record(
        cart: any(named: 'cart'),
        academicYearId: 'ay-1',
        expectedDue: MoneyBag.from(const Money(500, 'USD')),
        cashierName: any(named: 'cashierName'),
      ),
    ).called(1);
    expect(cubit.state.done?.change, MoneyBag.from(const Money(1500, 'USD')));
    expect(cubit.state.cart.isEmpty, isTrue);
    expect(pos.store.saved.isEmpty, isTrue);
  });

  test('une ligne qui sort retient l\'encaissement', () async {
    final cubit = pos.cubit();
    await cubit.open('ay-1');
    cubit.add(journalArticle, quantities: const {null: 1});
    cubit.add(poloArticle, quantities: const {'AGE_6': 1});
    final key = cubit.state.cart.lines.first.key;
    expect(cubit.startRemoving(key), isTrue);
    await cubit.collect();
    verifyNever(
      () => pos.record(
        cart: any(named: 'cart'),
        academicYearId: any(named: 'academicYearId'),
        expectedDue: any(named: 'expectedDue'),
        cashierName: any(named: 'cashierName'),
      ),
    );
    cubit.removeLine(key);
    expect(cubit.state.leaving, isEmpty);
    expect(cubit.state.cart.lines, hasLength(1));
  });

  test('page quittée pendant l\'écriture : le panier rangé se vide', () async {
    final answer = Completer<void>();
    pos.saleWaits(answer.future);
    final cubit = pos.cubit();
    await cubit.open('ay-1');
    cubit.add(journalArticle, quantities: const {null: 1});

    final collecting = cubit.collect();
    await cubit.close();
    answer.complete();
    await collecting;

    expect(pos.store.saved.isEmpty, isTrue);
  });

  test('une vente refusée garde le panier et le dit', () async {
    pos.saleFails(const StorageFailure('x'));
    final cubit = pos.cubit();
    await cubit.open('ay-1');
    cubit.add(journalArticle, quantities: const {null: 1});
    await cubit.collect();

    expect(cubit.state.saleFailure, isA<StorageFailure>());
    expect(cubit.state.cart.articleCount, 1);
    expect(cubit.state.done, isNull);
  });

  test('le payeur reconnu appartient au numéro qui l\'a produit', () async {
    final cubit = pos.cubit();
    await cubit.open('ay-1');
    await cubit.setPayer(const CartPayer(phoneNumber: '+243810220145'));
    expect(cubit.state.payerMatch?.lastName, 'NDOMBO');

    await cubit.setPayer(const CartPayer(phoneNumber: '+24381'));
    expect(cubit.state.payerMatch, isNull);
  });
}
