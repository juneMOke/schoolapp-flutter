import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les libellés de l'écran, calculés hors des widgets pour être testés seuls.
abstract final class FeesLabels {
  /// L'ordre de lecture de l'app : le dollar d'abord, puis le franc, puis
  /// toute autre devise par code (TRANS-06).
  static const List<String> currencyOrder = ['USD', 'CDF'];

  static List<T> inCurrencyOrder<T>(
    List<T> items,
    String Function(T item) currencyOf,
  ) {
    int rank(T item) {
      final index = currencyOrder.indexOf(currencyOf(item));
      return index < 0 ? currencyOrder.length : index;
    }

    return [...items]..sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : currencyOf(a).compareTo(currencyOf(b));
    });
  }

  /// « dollars », « francs » ; le code pour toute autre devise.
  static String currencyName(String currency, AppLocalizations l10n) =>
      switch (currency) {
        'USD' => l10n.feesCurrencyUsd,
        'CDF' => l10n.feesCurrencyCdf,
        _ => currency,
      };

  static String money(int cents, String currency) =>
      MoneyFormat.format(Money.parse(cents, currency));

  /// Le haut de l'axe d'une courbe en centimes : trois graduations rondes
  /// (1, 2, 2,5 ou 5 × 10ⁿ) qui couvrent le plus haut point. Sans cela, le
  /// haut du cadre tombe entre deux graduations et son libellé chevauche le
  /// précédent.
  static double axisMax(int maxCents) {
    final rough = (maxCents <= 0 ? 100 : maxCents) / 3;
    final magnitude = math.pow(10, (math.log(rough) / math.ln10).floor());
    final step = [
      1,
      2,
      2.5,
      5,
      10,
    ].map((m) => m * magnitude).firstWhere((s) => s >= rough);
    return step * 3;
  }

  /// Un libellé d'axe, court : « 4 000 $ », « 750 k FC », « 7,5 M FC ».
  static String axisMoney(double cents, String currency) {
    final units = cents / 100;
    final symbol = MoneyFormat.symbolOf(currency);
    final (value, suffix) = units >= 1e6
        ? (units / 1e6, ' M')
        : units >= 1e4
        ? (units / 1e3, ' k')
        : (units, '');
    return '${_axisNumber(value)}$suffix\u00a0$symbol';
  }

  /// « 4 000 », « 7,5 » : une décimale au plus, virgule et espace français.
  static String _axisNumber(double value) {
    final tenths = (value * 10).round();
    final whole = (tenths ~/ 10).toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => '\u00a0',
    );
    return tenths % 10 == 0 ? whole : '$whole,${tenths % 10}';
  }

  /// « samedi 29 août 2026 » pour un jour, « 1 oct. – 22 oct. 2026 » sinon.
  static String span(FeesTrendSpan span, BuildContext context) {
    final material = MaterialLocalizations.of(context);
    if (span.isSingleDay) return material.formatFullDate(span.from);
    return '${material.formatMediumDate(span.from)} – '
        '${material.formatMediumDate(span.to)}';
  }

  /// « 29 août » pour un jour, « 1 oct. – 22 oct. » sinon : la forme qui
  /// tient dans une tuile de téléphone.
  static String shortSpan(FeesTrendSpan span, BuildContext context) {
    final material = MaterialLocalizations.of(context);
    if (span.isSingleDay) return material.formatShortMonthDay(span.from);
    return '${material.formatShortMonthDay(span.from)} – '
        '${material.formatShortMonthDay(span.to)}';
  }

  /// La légende sous la période : contre quoi la tendance compare. `null`
  /// quand aucune devise n'a de période comparable.
  static String? comparedTo(FeesDashboard dashboard, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    for (final block in dashboard.currencies) {
      final previous = block.trend.previous;
      if (previous != null) return l10n.feesComparedTo(span(previous, context));
    }
    return null;
  }

  /// « +34 % », « −12 % », « 0 % » (« +34% » en anglais) : le signe moins
  /// typographique, l'espace selon la langue.
  static String percent(int value, AppLocalizations l10n) =>
      l10n.feesPercentSigned(
        value > 0
            ? '+'
            : value < 0
            ? '−'
            : '',
        '${value.abs()}',
      );

  /// L'étiquette courte d'une barre, selon le grain annoncé par le serveur.
  static String bucketLabel(String key, String granularity) {
    final parts = key.split('-');
    if (parts.length == 2) return '${parts[1]}/${parts[0].substring(2)}';
    if (parts.length != 3) return key;
    return '${parts[2]}/${parts[1]}';
  }

  /// La date lisible d'une clé de barre, pour une phrase.
  static String bucketPhrase(
    String key,
    String granularity,
    BuildContext context,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final parsed = DateTime.tryParse(key.length == 7 ? '$key-01' : key);
    if (parsed == null) return key;
    final material = MaterialLocalizations.of(context);
    return switch (granularity) {
      'month' => material.formatMonthYear(parsed),
      'week' => l10n.feesWeekOf(material.formatMediumDate(parsed)),
      _ => material.formatFullDate(parsed),
    };
  }
}
