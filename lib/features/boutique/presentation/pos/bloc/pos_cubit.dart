import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/exchange_rate_reader.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_catalog.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_payer.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_payer.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/recorded_sale.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_cart_store.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_checkout.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_delivery.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/boutique_stock_use_cases.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/find_boutique_payer_use_case.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/get_boutique_catalog_use_case.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/record_boutique_sale_use_case.dart';

part 'pos_state.dart';

/// Le point de vente : le catalogue et son stock, le panier, l'encaissement.
class PosCubit extends Cubit<PosState> {
  final GetBoutiqueCatalogUseCase _catalog;
  final GetBoutiqueStockUseCase _stock;
  final FindBoutiquePayerUseCase _findPayer;
  final RecordBoutiqueSaleUseCase _record;
  final ExchangeRateReader _rates;
  final BoutiqueCartStore _store;
  final IdGenerator _ids;
  final DateTime Function() _now;

  String _yearId = '';
  int _load = 0;

  PosCubit({
    required GetBoutiqueCatalogUseCase catalog,
    required GetBoutiqueStockUseCase stock,
    required FindBoutiquePayerUseCase findPayer,
    required RecordBoutiqueSaleUseCase record,
    required ExchangeRateReader rates,
    required BoutiqueCartStore store,
    required IdGenerator ids,
    DateTime Function() now = DateTime.now,
  }) : _catalog = catalog,
       _stock = stock,
       _findPayer = findPayer,
       _record = record,
       _rates = rates,
       _store = store,
       _ids = ids,
       _now = now,
       super(const PosState());

  /// Ouvre la caisse sur une année ; le panier laissé là se retrouve.
  Future<void> open(String academicYearId) async {
    _yearId = academicYearId;
    emit(PosState(query: state.query, family: state.family));
    await _read(restore: true);
  }

  /// Relit le catalogue, le stock et le taux ; le panier reste.
  Future<void> refresh() => _read(restore: state.status != PosStatus.ready);

  Future<void> _read({required bool restore}) async {
    final load = ++_load;
    if (state.status == PosStatus.failure) {
      emit(state.copyWith(status: PosStatus.loading, failure: () => null));
    }
    final (catalog, stock, rates) = await (
      _catalog(_yearId),
      _stock(),
      _rates.forCurrentSchool(),
    ).wait;
    if (isClosed || load != _load) return;
    final failure = catalog.fold((f) => f, (_) => null);
    if (failure != null) {
      // Une relecture manquée ne ferme pas une caisse déjà ouverte.
      if (state.status != PosStatus.ready) {
        emit(state.copyWith(status: PosStatus.failure, failure: () => failure));
      }
      return;
    }
    final read = catalog.getOrElse(() => state.catalog);
    final saved = restore
        ? await _store.read(academicYearId: _yearId, articles: read.articles)
        : null;
    if (isClosed || load != _load) return;
    emit(
      state.copyWith(
        status: PosStatus.ready,
        failure: () => null,
        catalog: read,
        // Un stock illisible n'arrête pas la vente : il vaut « jamais compté ».
        stock: stock.getOrElse(() => state.stock),
        rate: () => CartCheckout.rateAt(rates, _now()),
        cart: (saved ?? state.cart).withArticles(read.articles),
      ),
    );
  }

  void search(String query) => emit(state.copyWith(query: query));

  void showFamily(ArticleFamily? family) =>
      emit(state.copyWith(family: () => family));

  void add(
    BoutiqueArticle article, {
    required Map<String?, int> quantities,
    CartBeneficiary? beneficiary,
  }) {
    if (!article.isSellable) return;
    final before = {
      for (final line in state.cart.lines) line.key: line.quantity,
    };
    final cart = state.cart.add(
      article,
      quantities: quantities,
      beneficiary: beneficiary,
      keyOf: _ids.newId,
    );
    _setCart(
      cart,
      freshLines: {
        for (final line in cart.lines)
          if (before[line.key] != line.quantity) line.key,
      },
      additions: state.additions + 1,
    );
  }

  void setQuantity(String key, int quantity) =>
      _setCart(state.cart.setQuantity(key, quantity));

  /// La ligne sort de l'écran ; [removeLine] la retire une fois sortie.
  bool startRemoving(String key) {
    if (isClosed || state.collecting) return false;
    emit(state.copyWith(leaving: {...state.leaving, key}));
    return true;
  }

  void removeLine(String key) {
    // La page a pu se fermer pendant la sortie.
    if (isClosed) {
      unawaited(
        _store.write(state.cart.removeLine(key), academicYearId: _yearId),
      );
      return;
    }
    emit(state.copyWith(leaving: {...state.leaving}..remove(key)));
    _setCart(state.cart.removeLine(key));
  }

  void assignStudent(String key, CartBeneficiary student) =>
      _setCart(state.cart.setBeneficiary(key, student));

  void clearStudent(String key) => _setCart(state.cart.clearBeneficiary(key));

  void setLevel(String key, String? levelId) =>
      _setCart(state.cart.setDeclaredLevel(key, levelId));

  void setPayMode(CartPayMode mode) => _setCart(state.cart.withPayMode(mode));

  /// Les prix en francs se paient en dollars, ou en francs.
  void payFrancsInDollars(bool value) =>
      _setCart(state.cart.withFrancsInDollars(value));

  /// La part réglée en dollars, quand le client paie dans les deux monnaies.
  void setDollars(int? cents) => _setCart(state.cart.withDollars(cents));

  void setReceived(String currency, int? cents) =>
      _setCart(state.cart.withReceived(currency, cents));

  void clearCart() {
    _setCart(state.cart.cleared());
    emit(state.copyWith(payerMatch: () => null));
  }

  Future<void> setPayer(CartPayer payer) async {
    final changed = payer.phoneNumber != state.cart.payer.phoneNumber;
    _setCart(state.cart.withPayer(payer));
    if (!changed) return;
    // La proposition appartient au numéro qui l'a produite.
    emit(state.copyWith(payerMatch: () => null));
    if (payer.phoneStatus != PayerPhoneStatus.usable) return;
    final match = await _findPayer(payer.phoneNumber);
    if (isClosed || state.cart.payer.phoneNumber != payer.phoneNumber) return;
    emit(state.copyWith(payerMatch: () => match));
  }

  /// Écrit la vente. Un second appui pendant l'écriture ne vend pas deux fois.
  Future<void> collect({String? cashierName}) async {
    final checkout = state.checkout;
    final due = checkout.due;
    if (state.collecting ||
        state.leaving.isNotEmpty ||
        due == null ||
        !checkout.canCollect) {
      return;
    }
    emit(state.copyWith(collecting: true, saleFailure: () => null));
    final result = await _record(
      cart: state.cart,
      academicYearId: _yearId,
      expectedDue: due,
      expectedFrancChangeCents: checkout.francChangeCents,
      cashierName: cashierName,
    );
    final sale = result.fold((_) => null, (sale) => sale);
    if (sale != null) {
      // Avant toute autre chose, même page quittée : un panier encaissé qui
      // reviendrait se vendrait une seconde fois.
      await _store.write(state.cart.cleared(), academicYearId: _yearId);
    }
    if (isClosed) return;
    if (sale == null) {
      emit(
        state.copyWith(
          collecting: false,
          saleFailure: () => result.fold((f) => f, (_) => null),
        ),
      );
      // Le taux ou le stock ont pu bouger : l'écran se remet à jour.
      unawaited(refresh());
      return;
    }
    emit(
      state.copyWith(
        collecting: false,
        cart: state.cart.cleared(),
        payerMatch: () => null,
        freshLines: const {},
        done: () => PosDone(
          sale: sale,
          paid: due,
          change: checkout.change,
          laterCount: sale.lines.fold(0, (sum, l) => sum + l.remaining),
        ),
      ),
    );
    unawaited(refresh());
  }

  void closeDone() => emit(state.copyWith(done: () => null));

  void _setCart(
    BoutiqueCart cart, {
    Set<String> freshLines = const {},
    int? additions,
  }) {
    if (state.collecting) return;
    emit(
      state.copyWith(
        cart: cart,
        saleFailure: () => null,
        freshLines: freshLines,
        additions: additions,
      ),
    );
    unawaited(_store.write(cart, academicYearId: _yearId));
  }
}
