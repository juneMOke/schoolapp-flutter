import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';

/// Les montants des écoles : entiers dans les totaux, abrégés dans une grille
/// (« 12,1 k $ », « 3,9 M FC »). Une monnaie à la fois, toujours.
abstract final class SchoolMoney {
  /// Les deux monnaies de l'écran, dans l'ordre où elles se lisent.
  static const currencies = ['USD', 'CDF'];

  static String full(MoneyAmount amount) =>
      MoneyFormat.compact(Money(_rounded(amount.cents), amount.currency));

  /// Un total se lit à l'unité : les centimes n'y disent rien.
  static int _rounded(int cents) => (cents / 100).round() * 100;

  static String short(MoneyAmount amount) {
    final units = amount.cents / 100;
    final size = units.abs();
    final symbol = MoneyFormat.symbolOf(amount.currency);
    String scaled(double value, String unit) {
      final text = value.abs() >= 99.95
          ? value.round().toString()
          : value.toStringAsFixed(1).replaceFirst('.0', '');
      return '${text.replaceFirst('.', ',')}${MoneyFormat.nbsp}$unit'
          '${MoneyFormat.nbsp}$symbol';
    }

    if (size >= 999500) return scaled(units / 1000000, 'M');
    if (size >= 10000) return scaled(units / 1000, 'k');
    return full(amount);
  }

  /// « 29,8 k $ · 1,2 M FC » ; `null` si rien n'y est. Une fiche a la place de
  /// dire les dollars en entier ([fullDollars]) : « 29 770 $ · 1,2 M FC ».
  static String? joined(
    List<MoneyAmount>? amounts, {
    bool fullDollars = false,
  }) {
    final parts = [
      for (final currency in currencies)
        if (of(amounts, currency) case final cents? when cents != 0)
          fullDollars && currency == 'USD'
              ? full(MoneyAmount(currency, cents))
              : short(MoneyAmount(currency, cents)),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  static int? of(List<MoneyAmount>? amounts, String currency) {
    for (final amount in amounts ?? const <MoneyAmount>[]) {
      if (amount.currency == currency) return amount.cents;
    }
    return null;
  }
}
