import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_money_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les textes de la page qui dépendent d'une valeur.
abstract final class BoutiqueStockText {
  /// « 10 $ », ou « 10 $ – 15 $ » quand les niveaux diffèrent.
  static String price(BoutiqueArticle a, AppLocalizations l10n) {
    final low = a.minPriceInCents;
    final high = a.maxPriceInCents;
    if (low == null || high == null) return l10n.boutiqueStockNoPrice;
    final from = BoutiqueMoneyFormat.compact(low, a.currency);
    return low == high
        ? from
        : '$from – ${BoutiqueMoneyFormat.compact(high, a.currency)}';
  }

  static bool variesByLevel(BoutiqueArticle a) =>
      a.pricingMode == PricingMode.prixParNiveau &&
      a.minPriceInCents != a.maxPriceInCents;

  static String untracked(ArticleFamily? family, AppLocalizations l10n) =>
      switch (family) {
        ArticleFamily.actes => l10n.boutiqueStockUntrackedActe,
        ArticleFamily.activites => l10n.boutiqueStockUntrackedActivity,
        _ => l10n.boutiqueStockUntrackedNote,
      };

  static String reason(InventoryGapReason reason, AppLocalizations l10n) =>
      switch (reason) {
        InventoryGapReason.damaged => l10n.boutiqueStockReasonDamaged,
        InventoryGapReason.lostOrStolen => l10n.boutiqueStockReasonLost,
        InventoryGapReason.previousCountError => l10n.boutiqueStockReasonError,
        InventoryGapReason.deliveredWithoutSale =>
          l10n.boutiqueStockReasonUnsold,
      };

  /// « +2 », « −2 », « 0 ».
  static String signed(int n) => n > 0
      ? '+$n'
      : n < 0
      ? '−${-n}'
      : '0';

  /// Pourquoi le serveur a refusé une réception ou un comptage. La file écrit
  /// le code, parfois entouré d'un texte.
  static String refusal(String? raw, AppLocalizations l10n) {
    final text = raw ?? '';
    bool has(String code) => text.contains(code);
    if (has('OPENING_REQUIRED')) return l10n.boutiqueStockRefOpeningRequired;
    if (has('STOCK_ALREADY_OPENED')) return l10n.boutiqueStockRefAlreadyOpened;
    if (has('REASON_REQUIRED')) return l10n.boutiqueStockRefReason;
    if (has('UNKNOWN_SIZE')) return l10n.boutiqueStockRefSize;
    if (has('ARTICLE_NOT_TRACKED')) return l10n.boutiqueStockRefUntracked;
    if (has('STOCK_ADJUST_FORBIDDEN')) return l10n.boutiqueStockRefForbidden;
    if (has('UNKNOWN_ARTICLE')) return l10n.boutiqueStockRefUnknownArticle;
    return l10n.boutiqueStockRefOther;
  }

  /// La suite d'une liste n'a pas pu se lire : rien n'était saisi.
  static String readFailure(Failure failure, AppLocalizations l10n) =>
      switch (failure) {
        NetworkFailure() => l10n.boutiqueStockNetworkMessage,
        InvalidCredentialsFailure() => l10n.boutiqueStockSessionMessage,
        UnauthorizedFailure() => l10n.boutiqueStockForbiddenMessage,
        _ => l10n.boutiqueStockServerMessage,
      };

  /// Un enregistrement en ligne refusé, dit dans la fenêtre : la saisie y
  /// reste.
  static String failure(Failure failure, AppLocalizations l10n) {
    final text = switch (failure) {
      ApiValidationFailure(detailCode: 'STOCK_SETTINGS_LOCKED') =>
        l10n.boutiqueStockErrLocked,
      ApiValidationFailure() => l10n.boutiqueStockErrInvalid,
      ConflictFailure() => l10n.boutiqueStockErrCodeTaken,
      NetworkFailure() => l10n.boutiqueStockErrNetwork,
      InvalidCredentialsFailure() => l10n.boutiqueStockErrSession,
      UnauthorizedFailure() => l10n.boutiqueStockErrForbidden,
      StorageFailure() => l10n.boutiqueStockGestureFailed,
      _ => l10n.boutiqueStockErrServer,
    };
    final incident = failure is ApiServerFailure ? failure.incidentId : null;
    return incident == null || incident.isEmpty
        ? text
        : '$text ${l10n.boutiqueStockErrIncident(incident)}';
  }
}
