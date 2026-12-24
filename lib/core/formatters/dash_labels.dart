import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les libellés communs aux tableaux de bord (Finances, Boutique) : montants
/// par devise, jours, tendance, caisses.
abstract final class DashLabels {
  /// Les devises dans l'ordre de l'écran : dollars, francs, puis le reste.
  static List<T> byCurrency<T>(Iterable<T> items, String Function(T) currency) {
    int rank(String c) => switch (c) {
      'USD' => 0,
      'CDF' => 1,
      _ => 2,
    };
    return items.toList()
      ..sort((a, b) => rank(currency(a)).compareTo(rank(currency(b))));
  }

  /// « 783 $ et 326 500 FC », jamais additionnés.
  static String amounts(List<Money> amounts, AppLocalizations l10n) {
    final parts = [
      for (final m in byCurrency(amounts, (m) => m.currency))
        if (m.amountInCents != 0) MoneyFormat.compact(m),
    ];
    if (parts.isEmpty) return MoneyFormat.compact(const Money(0, 'USD'));
    if (parts.length == 1) return parts.single;
    return l10n.finDashAmountsAnd(
      parts.sublist(0, parts.length - 1).join(', '),
      parts.last,
    );
  }

  /// « samedi 5 septembre 2026 ».
  static String weekdayLong(DateTime day, AppLocalizations l10n) =>
      '${l10n.finDashWeekday(day.weekday.toString())} '
      '${formatLongDay(day, l10n)}';

  /// « sam 5 » sous une barre du rythme d'« Aujourd'hui ».
  static String weekdayShort(DateTime day, AppLocalizations l10n) =>
      '${l10n.finDashWeekdayShort(day.weekday.toString())} ${day.day}';

  /// « septembre 2026 ».
  static String monthYear(DateTime day, AppLocalizations l10n) {
    final long = formatLongDay(DateTime(day.year, day.month, 2), l10n);
    return long.replaceFirst(RegExp(r'^2 '), '');
  }

  /// « +19 % » / « −4 % ».
  static String percent(int value, AppLocalizations l10n) =>
      l10n.finDashTrendPercent(value >= 0 ? '+$value' : '−${-value}');

  /// « Caisse dollars » / « Caisse francs ».
  static String till(String currency, AppLocalizations l10n) =>
      switch (currency) {
        'USD' => l10n.finDashTillUsd,
        'CDF' => l10n.finDashTillCdf,
        _ => l10n.finDashTillOther(currency),
      };

  static String _two(int v) => v.toString().padLeft(2, '0');

  /// « 05/09 » d'un instant, à l'heure de l'école.
  static String shortDay(DateTime instant) {
    final w = SchoolTime.wallClock(instant);
    return '${_two(w.day)}/${_two(w.month)}';
  }

  /// « 16:45 » d'un instant, à l'heure de l'école.
  static String time(DateTime instant) {
    final w = SchoolTime.wallClock(instant);
    return '${_two(w.hour)}:${_two(w.minute)}';
  }

  /// Un tender porte « unités reçues pour une unité du frais » (avenant A2) :
  /// des dollars reçus pour un frais en francs portent le taux inverse
  /// (1/2850). La fiche dit toujours « 1 $ = 2 850 FC ».
  static String rate(num rate) => MoneyFormat.amountOnly(
    Money(((rate > 0 && rate < 1 ? 1 / rate : rate) * 100).round(), 'CDF'),
  );
}
