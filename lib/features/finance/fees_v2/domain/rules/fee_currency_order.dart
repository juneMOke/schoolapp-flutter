import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

/// L'ordre des devises à l'écran : USD, CDF, puis les autres (règle v1 des
/// écrans Finances). Un sac reste une ligne par devise : jamais de somme.
abstract final class FeeCurrencyOrder {
  static int rank(String currency) =>
      switch (CurrencyCode.normalize(currency)) {
        CurrencyCode.usd => 0,
        CurrencyCode.cdf => 1,
        _ => 2,
      };

  static List<Money> entries(MoneyBag bag) {
    final list = [...bag.withoutZeros.entries];
    list.sort((a, b) {
      final r = rank(a.currency).compareTo(rank(b.currency));
      return r != 0 ? r : a.currency.compareTo(b.currency);
    });
    return list;
  }
}
