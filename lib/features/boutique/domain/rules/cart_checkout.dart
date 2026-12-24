import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_blocker.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_payer.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/boutique_cash_settlement.dart';

/// Le montant a changé entre l'écran et l'écriture (taux ou grille descendus
/// entre-temps) : rien n'est vendu, la caissière relit le nouveau montant.
class SaleAmountChangedFailure extends Failure {
  const SaleAmountChangedFailure() : super('Montant à encaisser changé');
}

/// Ce que le comptoir doit encaisser pour un panier, et ce qui l'en empêche.
class CartCheckout extends Equatable {
  final BoutiqueCart cart;

  /// `null` : des dollars à régler en francs, sans taux du jour.
  final BoutiqueCashSettlement? settlement;

  /// Le taux appliqué, quand le panier convertit des dollars.
  final ExchangeRate? rate;

  const CartCheckout._(this.cart, this.settlement, this.rate);

  factory CartCheckout.of(BoutiqueCart cart, {ExchangeRate? usdToCdf}) =>
      CartCheckout._(
        cart,
        BoutiqueCashSettlement.of(
          due: cart.totals,
          payInFrancs: cart.paysInFrancs,
          usdToCdf: usdToCdf,
        ),
        cart.paysInFrancs &&
                cart.totals.entries.any((m) => m.currency == CurrencyCode.usd)
            ? usdToCdf
            : null,
      );

  /// Le taux de guichet en vigueur. Une horloge en retard sur le premier taux
  /// publié prend ce premier taux, comme au guichet des frais.
  static ExchangeRate? rateAt(List<ExchangeRate> rates, DateTime now) =>
      ExchangeRates.at(
        rates,
        base: CurrencyCode.usd,
        quote: CurrencyCode.cdf,
        moment: now,
        fallbackToEarliest: true,
      );

  String get currency =>
      cart.paysInFrancs ? CurrencyCode.cdf : CurrencyCode.usd;

  /// Le montant à encaisser ; `null` sans taux.
  Money? get due {
    final tenders = settlement?.tenders;
    if (tenders == null) return null;
    return Money(tenders.fold(0, (sum, t) => sum + t.amountInCents), currency);
  }

  /// Reçu − dû : positif, la monnaie à rendre ; négatif, ce qu'il manque.
  /// `null` tant que rien n'est saisi.
  int? get balanceCents {
    final received = cart.receivedCents;
    final amount = due;
    return received == null || amount == null
        ? null
        : received - amount.amountInCents;
  }

  int get changeCents => (balanceCents ?? 0) > 0 ? balanceCents! : 0;

  /// Ce qui manque avant d'encaisser (R11). Un panier vide se dit seul.
  List<CartBlocker> get blockers {
    if (cart.isEmpty) return const [CartBlocker(CartBlockerKind.emptyCart)];
    return [
      if (cart.unresolvedLines > 0)
        CartBlocker(
          CartBlockerKind.linesWithoutLevel,
          count: cart.unresolvedLines,
        ),
      if (settlement == null) const CartBlocker(CartBlockerKind.missingRate),
      if (settlement?.tenders.any((t) => t.amountInCents == 0) ?? false)
        const CartBlocker(CartBlockerKind.tooSmallForFrancs),
      if ((balanceCents ?? 0) < 0)
        const CartBlocker(CartBlockerKind.insufficientCash),
      if (cart.payer.phoneStatus == PayerPhoneStatus.incomplete)
        const CartBlocker(CartBlockerKind.incompletePhone),
    ];
  }

  bool get canCollect => blockers.isEmpty;

  @override
  List<Object?> get props => [cart, settlement, rate];
}
