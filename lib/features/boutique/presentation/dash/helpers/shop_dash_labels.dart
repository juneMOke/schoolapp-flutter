import 'package:school_app_flutter/features/boutique/domain/entities/dashboard/provisional_sales.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

abstract final class ShopDashLabels {
  static String period(ShopPeriod period, AppLocalizations l10n) =>
      switch (period) {
        ShopPeriod.today => l10n.finDashPeriodToday,
        ShopPeriod.week => l10n.finDashPeriodWeek,
        ShopPeriod.month => l10n.finDashPeriodMonth,
        ShopPeriod.year => l10n.shopDashPeriodYear,
        ShopPeriod.all => l10n.shopJournalChipAll,
      };

  /// « septembre 2026 », « samedi 5 septembre 2026 » : la fenêtre servie.
  static String span(
    ShopPeriod period,
    DateTime from,
    DateTime to,
    AppLocalizations l10n,
  ) => switch (period) {
    ShopPeriod.today => DashLabels.weekdayLong(to, l10n),
    ShopPeriod.week => days(from, to, l10n),
    ShopPeriod.month => DashLabels.monthYear(from, l10n),
    ShopPeriod.year => l10n.shopDashSince(formatLongDay(from, l10n)),
    ShopPeriod.all => l10n.shopJournalChipAll,
  };

  static String days(DateTime from, DateTime to, AppLocalizations l10n) =>
      from == to
      ? DashLabels.weekdayLong(from, l10n)
      : l10n.finDashWindowWeek(
          formatLongDay(from, l10n),
          formatLongDay(to, l10n),
        );

  static String detail(ShopDashboard d, AppLocalizations l10n) =>
      span(d.period, d.from, d.to, l10n);

  /// Ce que le journal couvre, d'après la page servie.
  static String journal(
    ShopDashWindow window,
    ShopJournalPage page,
    AppLocalizations l10n,
  ) {
    if (window.hasDays) return days(window.from!, window.to!, l10n);
    final from = page.from;
    final to = page.to;
    return from == null || to == null
        ? period(window.period, l10n)
        : span(window.period, from, to, l10n);
  }

  /// La tranche comparée : « août, 1er → 5 ».
  static String against(ShopDashboard d, AppLocalizations l10n) {
    final from = d.comparedFrom;
    final to = d.comparedTo;
    if (from == null || to == null) return l10n.finDashNothingToCompare;
    return switch (d.period) {
      ShopPeriod.today => l10n.finDashLastWeekday(
        l10n.finDashWeekday('${from.weekday}'),
      ),
      ShopPeriod.week => l10n.finDashPreviousWeek,
      _ => l10n.finDashPreviousMonthSpan(
        l10n.finDashMonthName('${from.month}'),
        to.day,
      ),
    };
  }

  /// « septembre 2026 · comparé à août, 1er → 5 » ; l'année ne compare pas.
  static String caption(ShopDashboard d, AppLocalizations l10n) => [
    detail(d, l10n),
    if (d.hasComparison) l10n.finDashComparedTo(against(d, l10n)),
  ].join(' · ');

  /// « 743 850 FC + 472 $ » : côte à côte, jamais additionnés.
  static String collected(List<Money> amounts) {
    final shown = francsFirst(amounts).where((m) => m.amountInCents != 0);
    return shown.isEmpty
        ? MoneyFormat.compact(const Money(0, 'USD'))
        : shown.map(MoneyFormat.compact).join(' + ');
  }

  /// Les francs d'abord, comme la tuile des recettes.
  static List<Money> francsFirst(List<Money> amounts) =>
      DashLabels.byCurrency(amounts, (m) => m.currency).reversed.toList();

  /// « 07/09 » d'un jour du calendrier — pas d'un instant : le passer par
  /// l'heure de l'école le ferait reculer d'un jour à l'est.
  static String dayMonth(DateTime day) =>
      '${day.day.toString().padLeft(2, '0')}/'
      '${day.month.toString().padLeft(2, '0')}';

  /// Au-dessus d'une barre : « 219k FC », le montant entier déborderait.
  static String barValue(Money money) =>
      money.currency == 'CDF' && money.amountInCents >= _thousand
      ? '${formatCount((money.amountInCents / _thousand).round())}k FC'
      : MoneyFormat.compact(money);

  static const _thousand = 100000;

  /// « Polo Lacoste · 12 ans ×2 ».
  static String item(ShopJournalItem item, AppLocalizations l10n) => [
    item.label,
    if (item.size case final size?) ' · ${articleSizeText(l10n, size)}',
    if (item.quantity > 1) ' ×${formatCount(item.quantity)}',
  ].join();

  /// « 05/09/2026 », à l'heure de l'école.
  static String day(DateTime instant) =>
      '${DashLabels.shortDay(instant)}/${SchoolTime.wallClock(instant).year}';

  /// « ETL-RV-2627-000181 » → « 000181 ».
  static String shortNumber(String number) => number.split('-').last;

  /// Les ventes pas encore envoyées ; `null` : aucune.
  static String? unsent(ProvisionalSales sales, AppLocalizations l10n) =>
      sales.isEmpty
      ? null
      : l10n.shopDashUnsent(
          sales.saleCount,
          formatCount(sales.saleCount),
          collected(sales.amounts.entries.toList()),
        );
}
