import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dashboard.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les libellés composés du tableau de bord : période, comparaison (V4 :
/// le serveur choisit la règle, l'écran l'écrit), montants par devise.
abstract final class FinDashLabels {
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

  /// La fenêtre comptée, en clair (D2).
  static String window(FinDashboard d, AppLocalizations l10n) =>
      switch (d.period) {
        FinDashPeriod.today => weekdayLong(d.periodEnd, l10n),
        FinDashPeriod.week => l10n.finDashWindowWeek(
          formatLongDay(d.periodStart, l10n),
          formatLongDay(d.periodEnd, l10n),
        ),
        FinDashPeriod.month => monthYear(d.periodStart, l10n),
        FinDashPeriod.schoolYear => l10n.finDashWindowSchoolYear(
          formatLongDay(d.periodStart, l10n),
        ),
        FinDashPeriod.custom => l10n.finDashWindowCustom(
          formatLongDay(d.periodStart, l10n),
          formatLongDay(d.periodEnd, l10n),
        ),
      };

  /// « comparé à 2025–2026 à la même date » ; `null` sans comparaison.
  static String comparison(FinDashboard d, AppLocalizations l10n) {
    final c = d.comparison;
    if (c == null) return l10n.finDashNothingToCompare;
    return l10n.finDashComparedTo(_against(c, d, l10n));
  }

  /// La période comparée seule, pour « vs {…} : 26 534 $ ».
  static String against(FinDashboard d, AppLocalizations l10n) {
    final c = d.comparison;
    return c == null ? l10n.finDashNothingToCompare : _against(c, d, l10n);
  }

  static String _against(
    FinComparison c,
    FinDashboard d,
    AppLocalizations l10n,
  ) => switch (c.kind) {
    FinComparisonKind.sameDayLastWeek => l10n.finDashLastWeekday(
      l10n.finDashWeekday(c.from.weekday.toString()),
    ),
    FinComparisonKind.previousWeek => l10n.finDashPreviousWeek,
    FinComparisonKind.previousMonth => l10n.finDashPreviousMonthSpan(
      l10n.finDashMonthName(c.from.month.toString()),
      c.to.day,
    ),
    FinComparisonKind.sameDateLastYear => l10n.finDashSameDateYear(
      previousSchoolYear(d.schoolYear),
    ),
    FinComparisonKind.previousSpan || FinComparisonKind.unknown =>
      l10n.finDashSpan(formatLongDay(c.from, l10n), formatLongDay(c.to, l10n)),
  };

  /// « 2026-2027 » → « 2025–2026 ».
  static String previousSchoolYear(String year) {
    final m = RegExp(r'^(\d{4})\D+(\d{4})$').firstMatch(year.trim());
    if (m == null) return year;
    final a = int.parse(m.group(1)!) - 1;
    final b = int.parse(m.group(2)!) - 1;
    return '$a–$b';
  }

  /// « 2026-2027 » → « 2026–2027 ».
  static String schoolYear(String year) => year.replaceAll('-', '–');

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

  /// « dollars » / « francs », dans une phrase.
  static String currencyWord(String currency, AppLocalizations l10n) =>
      switch (currency) {
        'USD' => l10n.finDashCurrencyUsd,
        'CDF' => l10n.finDashCurrencyCdf,
        _ => currency,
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

  /// « 05/09 16:45 » (journal) ou « 05/09 à 16:45 » ([withAt]).
  static String dayTime(
    DateTime instant,
    AppLocalizations l10n, {
    bool withAt = false,
  }) => withAt
      ? l10n.finDashDayAt(shortDay(instant), time(instant))
      : '${shortDay(instant)} ${time(instant)}';

  /// « 2 850 » : les francs d'un dollar.
  ///
  /// Un tender porte « unités reçues pour une unité du frais » (avenant A2) :
  /// des dollars reçus pour un frais en francs portent le taux inverse
  /// (1/2850). La fiche dit toujours « 1 $ = 2 850 FC ».
  static String rate(num rate) => MoneyFormat.amountOnly(
    Money(((rate > 0 && rate < 1 ? 1 / rate : rate) * 100).round(), 'CDF'),
  );
}
