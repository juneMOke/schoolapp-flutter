import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/decimal_rate.dart';

/// Ce que le fil dit d'un prix en francs payé en dollars, lu sans jamais
/// échouer : une vente encaissée ne se perd pas pour un champ illisible.
abstract final class ShopChangeGiven {
  /// `changeGiven` : la monnaie rendue en francs, en centimes ; `null` : aucune.
  static int? fromWire(Object? raw) {
    if (raw is! List) return null;
    var cents = 0;
    for (final entry in raw) {
      if (entry is! Map) continue;
      final currency = '${entry['currency'] ?? ''}';
      final amount = entry['amountInCents'];
      if (amount is num &&
          CurrencyCode.normalize(currency) == CurrencyCode.cdf) {
        cents += amount.toInt();
      }
    }
    return cents > 0 ? cents : null;
  }

  /// Le taux en toutes décimales quand les micro-unités l'arrondiraient.
  static String? exactRate(Object? raw) {
    final rate = DecimalRate.fromWire(raw);
    return rate == null || !rate.isPositive || rate.fitsMicros
        ? null
        : rate.toDecimalString();
  }
}
