import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_bucket_range.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_block.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_tile_face.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les textes du Tableau de bord des dépenses.
abstract final class ExpenseOverviewLabels {
  /// « 420 $ + 60 500 FC » ; « — » s'il n'y a rien.
  static String amounts(Map<String, ExpenseStatsTally> byCurrency) {
    final parts = [
      for (final e in byCurrency.entries)
        if (e.value.count > 0)
          ExpenseRegisterLabels.amount(e.value.amount, e.key),
    ];
    return parts.isEmpty ? '—' : parts.join(' + ');
  }

  static List<ExpenseTileFigure> figures(
    Map<String, ExpenseStatsTally> byCurrency,
  ) => [
    for (final currency in ExpenseTiles.currencies)
      ExpenseTileFigure(
        byCurrency[currency]?.amount ?? 0,
        (v) => ExpenseRegisterLabels.amount(v, currency),
      ),
  ];

  /// « En francs », en tête d'une carte.
  static String title(AppLocalizations l10n, String currency) =>
      switch (currency) {
        'CDF' => l10n.depTdbInCdf,
        'USD' => l10n.depTdbInUsd,
        _ => l10n.depTdbInOther(currency),
      };

  /// « en francs », dans une phrase.
  static String inline(AppLocalizations l10n, String currency) {
    final text = title(l10n, currency);
    return text.substring(0, 1).toLowerCase() + text.substring(1);
  }

  /// « 1,9 M », « 4,6 k » : un repère d'axe, jamais un montant à recopier.
  static String short(BuildContext context, int cents) {
    final units = cents / 100;
    final (value, suffix) = units >= 1000000
        ? (units / 1000000, ' M')
        : units >= 1000
        ? (units / 1000, ' k')
        : (units, '');
    return '${_oneDecimal(context, value)}$suffix';
  }

  /// « 4,6 », « 5 » : une décimale au plus, à la virgule en français.
  static String _oneDecimal(BuildContext context, double value) {
    // Trois chiffres suffisent : « 925 k », pas « 924,5 k ».
    final text = value.toStringAsFixed(value >= 100 ? 0 : 1);
    if (text.endsWith('.0')) return text.substring(0, text.length - 2);
    return Localizations.localeOf(context).languageCode == 'fr'
        ? text.replaceFirst('.', ',')
        : text;
  }

  static String shortMoney(BuildContext context, int cents, String currency) =>
      '${short(context, cents)}${MoneyFormat.nbsp}'
      '${MoneyFormat.symbolOf(currency)}';

  /// « 2025-2026 » pour « 2026-2027 » ; `null` si l'année ne se lit pas.
  static String? previousYear(String schoolYear) {
    final years = RegExp(r'^(\d{4})\D+(\d{4})$').firstMatch(schoolYear);
    if (years == null) return null;
    return '${int.parse(years[1]!) - 1}-${int.parse(years[2]!) - 1}';
  }

  /// L'année précédente, nommée par ses dates quand elles se lisent.
  static String previousLabel(AppLocalizations l10n, String schoolYear) =>
      previousYear(schoolYear) ?? l10n.depTdbPrevious;

  static String signed(AppLocalizations l10n, int percent) =>
      l10n.depTdbPercent(percent).replaceFirst('-', '−').withPlus(percent > 0);

  /// « le jour même » sous 0,3 jour, « 1,4 jour » ensuite, « — » sans cas.
  static String delay(BuildContext context, double? days) {
    final l10n = AppLocalizations.of(context)!;
    if (days == null) return '—';
    if (days < 0.3) return l10n.depTdbSameDay;
    return l10n.depTdbDelayDays(
      _oneDecimal(context, days),
      days < 2 ? 1 : days.floor(),
    );
  }

  /// Sous une barre : « sept. », « S » serré, ou le jour.
  static String bucket(
    BuildContext context,
    ExpenseOverviewBucket bucket, {
    required bool tight,
  }) {
    final from = ExpenseBucketRange.start(bucket);
    if (!ExpenseBucketRange.isMonth(bucket)) return '${from.day}';
    final month = FinFeesText.monthShort(from, AppLocalizations.of(context)!);
    return tight ? month.substring(0, 1).toUpperCase() : month.toLowerCase();
  }

  /// « août 2026 », « 5 septembre 2026 », ou « du … au … ».
  static String days(BuildContext context, ExpenseDateRange range) {
    final l10n = AppLocalizations.of(context)!;
    final last = DateTime(range.from.year, range.from.month + 1, 0);
    if (range.from.day == 1 && range.to == last) {
      return MaterialLocalizations.of(context).formatMonthYear(range.from);
    }
    final from = formatLongDay(range.from, l10n);
    return range.from == range.to
        ? from
        : l10n.depRegRange(from, formatLongDay(range.to, l10n));
  }
}

extension on String {
  String withPlus(bool positive) => positive ? '+$this' : this;
}
