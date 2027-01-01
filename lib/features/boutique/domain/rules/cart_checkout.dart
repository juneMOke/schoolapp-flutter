import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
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

  /// Le taux appliqué, quand une part se règle dans l'autre monnaie.
  final ExchangeRate? rate;

  const CartCheckout._(this.cart, this.settlement, this.rate);

  factory CartCheckout.of(BoutiqueCart cart, {ExchangeRate? usdToCdf}) {
    final settlement = BoutiqueCashSettlement.of(
      due: cart.totals,
      dollarsInCents: switch (cart.payMode) {
        CartPayMode.dollars => null,
        CartPayMode.francs => 0,
        CartPayMode.both => cart.dollarsCents ?? 0,
      },
      usdToCdf: usdToCdf,
      francsInDollars: cart.francsInDollars,
    );
    final converts =
        settlement?.tenders.any((t) => t.currency != t.pivotCurrency) ?? false;
    return CartCheckout._(cart, settlement, converts ? usdToCdf : null);
  }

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

  /// Le montant à encaisser, par devise ; `null` sans taux.
  MoneyBag? get due {
    final tenders = settlement?.tenders;
    if (tenders == null) return null;
    if (tenders.isEmpty) {
      return MoneyBag.from(
        Money(
          0,
          cart.payMode == CartPayMode.francs
              ? CurrencyCode.cdf
              : CurrencyCode.usd,
        ),
      );
    }
    return MoneyBag.sumBy(tenders, (t) => Money(t.amountInCents, t.currency));
  }

  /// Le client partage la part en dollars entre les deux monnaies.
  bool get splits =>
      cart.payMode == CartPayMode.both && cart.dollarsDueCents > 0;

  /// Les devises où le client peut tendre plus que son dû. En partage, les
  /// dollars donnés sont le dû en dollars : rien ne s'en rend.
  List<String> get receivable => [
    for (final money in due?.entries.reversed ?? const <Money>[])
      if (!splits || money.currency != CurrencyCode.usd) money.currency,
  ];

  /// Reçu − dû : positif, la monnaie à rendre ; négatif, ce qu'il manque.
  /// `null` tant que rien n'est saisi.
  int? balanceIn(String currency) {
    final received = cart.receivedCents[currency];
    final amount = due?.amountIn(currency);
    return received == null || amount == null || !receivable.contains(currency)
        ? null
        : received - amount.amountInCents;
  }

  /// La monnaie en francs d'un prix en francs payé en dollars entiers.
  int get francChangeCents => settlement?.changeCdfCents ?? 0;

  /// La monnaie à rendre, par devise ; vide quand il n'y en a pas.
  MoneyBag get change => MoneyBag.of([
    if (francChangeCents > 0) Money(francChangeCents, CurrencyCode.cdf),
    for (final currency in receivable)
      if (balanceIn(currency) case final cents? when cents > 0)
        Money(cents, currency),
  ]);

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
      if (splits && (cart.dollarsCents ?? 0) <= 0)
        const CartBlocker(CartBlockerKind.missingDollars)
      else if (splits && cart.dollarsCents! >= cart.dollarsDueCents)
        const CartBlocker(CartBlockerKind.dollarsCoverAll),
      if (receivable.any((currency) => (balanceIn(currency) ?? 0) < 0))
        const CartBlocker(CartBlockerKind.insufficientCash),
      if (cart.payer.phoneStatus == PayerPhoneStatus.incomplete)
        const CartBlocker(CartBlockerKind.incompletePhone),
    ];
  }

  bool get canCollect => blockers.isEmpty;

  @override
  List<Object?> get props => [cart, settlement, rate];
}
