import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_blocker.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_checkout.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_delivery.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les phrases du point de vente qui dépendent d'un état.
abstract final class PosText {
  static const String none = '—';

  static String money(int cents, String currency) =>
      MoneyFormat.compact(Money.parse(cents, currency));

  /// « 10 $ » ou « 10 $ – 15 $ ».
  static String priceRange(BoutiqueArticle article) {
    final min = article.minPriceInCents;
    final max = article.maxPriceInCents;
    if (min == null || max == null) return none;
    final low = money(min, article.currency);
    return min == max ? low : '$low – ${money(max, article.currency)}';
  }

  /// Sous le titre de la popin d'ajout.
  static String priceRule(BoutiqueArticle article, AppLocalizations l10n) =>
      !article.requiresLevel
      ? l10n.boutiquePosUniquePrice(priceRange(article))
      : article.sizeScheme.hasSizes
      ? l10n.boutiquePosLevelPrice(priceRange(article))
      : l10n.boutiquePosLevelPriceNoSize(priceRange(article));

  /// « Uniforme · tailles par âge ».
  static String familyLine(BoutiqueArticle article, AppLocalizations l10n) {
    final family = BoutiqueFamilyStyle.labelOf(article.family, l10n);
    return switch (article.sizeScheme) {
      SizeScheme.age => l10n.boutiquePosFamilyByAge(family),
      SizeScheme.letter => l10n.boutiquePosFamilyByLetter(family),
      SizeScheme.none => family,
    };
  }

  /// La pastille de stock d'une carte (R3).
  static (String, EtTone) stock(
    BoutiqueArticle article,
    BoutiqueStock stock,
    AppLocalizations l10n,
  ) {
    if (!article.stockTracked) {
      return (l10n.boutiquePosUntracked, EtTone.neutral);
    }
    if (!stock.isOpened(article)) {
      return (l10n.boutiquePosUncounted, EtTone.neutral);
    }
    final available = stock.availableOf(article);
    if (available == 0) return (l10n.boutiquePosOut, EtTone.danger);
    if (stock.countOf(article, StockState.outOfStock) > 0) {
      return (l10n.boutiquePosInStockGaps(available), EtTone.warn);
    }
    if (stock.countOf(article, StockState.low) > 0) {
      return (l10n.boutiquePosInStockLow(available), EtTone.warn);
    }
    return (l10n.boutiquePosInStock(available), EtTone.ok);
  }

  /// La disponibilité d'une taille, compte tenu du panier et de ce qui se
  /// choisit maintenant ; `null` : le stock de l'article ne se surveille pas.
  static (String, EtTone)? availability(
    BoutiqueArticle article,
    BoutiqueStock stock,
    AppLocalizations l10n, {
    required String? size,
    required int inCart,
    required int picked,
  }) {
    if (!CartDelivery.controls(article, stock)) return null;
    final left = leftOf(article, stock, size: size, inCart: inCart);
    final later = picked > left ? picked - left : 0;
    if (later > 0) {
      return (l10n.boutiquePosAvailableLater(later, left), EtTone.warn);
    }
    if (left == 0) return (l10n.boutiquePosOutSellable, EtTone.warn);
    return (l10n.boutiquePosAvailable(left), EtTone.ok);
  }

  static int leftOf(
    BoutiqueArticle article,
    BoutiqueStock stock, {
    required String? size,
    required int inCart,
  }) {
    final left = stock.levelOf(article, size).available - inCart;
    return left < 0 ? 0 : left;
  }

  /// « 10 $ + 14 500 FC » : les dollars d'abord, jamais additionnés.
  static String bag(MoneyBag amounts) =>
      amounts.entries.reversed.map(MoneyFormat.compact).join(' + ');

  /// « 43 000 FC », ou « — » sans taux.
  static String due(CartCheckout checkout) {
    final due = checkout.due;
    return due == null ? none : bag(due);
  }

  /// « Il manque : … » (R11).
  static String missing(CartCheckout checkout, AppLocalizations l10n) =>
      l10n.boutiquePosMissing(
        [
          for (final blocker in checkout.blockers)
            switch (blocker.kind) {
              CartBlockerKind.emptyCart => l10n.boutiquePosCartEmpty,
              CartBlockerKind.linesWithoutLevel => l10n.boutiquePosMissingLines(
                blocker.count,
              ),
              CartBlockerKind.missingRate => l10n.boutiquePosNoRate,
              CartBlockerKind.tooSmallForFrancs => l10n.boutiquePosTooSmall,
              CartBlockerKind.missingDollars => l10n.boutiquePosMissingDollars,
              CartBlockerKind.dollarsCoverAll =>
                l10n.boutiquePosDollarsCoverAll,
              CartBlockerKind.insufficientCash => l10n.boutiquePosMissingCash,
              CartBlockerKind.incompletePhone => l10n.boutiquePosMissingPhone,
            },
        ].join(' · '),
      );
}
