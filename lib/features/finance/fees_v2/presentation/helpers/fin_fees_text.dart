import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_currency_order.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mises en forme de l'écran : montants, devises, dates.
abstract final class FinFeesText {
  /// « 300 $ + 85 000 FC » : une ligne, les devises côte à côte, jamais
  /// additionnées (A6). Vide : « — ».
  static String bag(MoneyBag bag) {
    final entries = FeeCurrencyOrder.entries(bag);
    if (entries.isEmpty) return '—';
    return entries.map(MoneyFormat.compact).join(' + ');
  }

  static String money(Money m) => MoneyFormat.compact(m);

  static String money2(int cents, String currency) =>
      MoneyFormat.compact(Money(cents, currency));

  /// « dollars » / « francs » (pastille de devise).
  static String currencyWord(String currency, AppLocalizations l10n) =>
      CurrencyCode.normalize(currency) == CurrencyCode.cdf
      ? l10n.finFeesCurrencyCdf
      : l10n.finFeesCurrencyUsd;

  static String symbol(String currency) => MoneyFormat.symbolOf(currency);

  /// « jeudi 20 août 2026 ».
  static String longDay(DateTime day, AppLocalizations l10n) =>
      l10n.finFeesLongDay(day);

  /// « Septembre 2026 ».
  static String month(DateTime month, AppLocalizations l10n) =>
      _capitalized(l10n.finFeesMonthYear(month));

  /// « SEPT » (pastille de date de l'échéancier).
  static String monthShort(DateTime day, AppLocalizations l10n) =>
      l10n.finFeesMonthShort(day).replaceAll('.', '').toUpperCase();

  /// « 05/09 ».
  static String dayMonth(DateTime day) => '${_two(day.day)}/${_two(day.month)}';

  /// « 01/10/2026 ».
  static String day(DateTime day) =>
      '${_two(day.day)}/${_two(day.month)}/${day.year}';

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String _capitalized(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
