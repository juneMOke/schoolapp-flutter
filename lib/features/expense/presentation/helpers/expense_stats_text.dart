import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un montant et sa devise, tels que le serveur les compte.
typedef ExpenseStatsAmount = ({String currency, int amount});

/// L'écriture des chiffres du tableau de bord serveur : chaque montant dans
/// **sa** devise, jamais converti ni additionné à une autre.
abstract final class ExpenseStatsText {
  static String money(int cents, String currency) =>
      MoneyFormat.format(Money.parse(cents, currency));

  static String compact(int cents, String currency) =>
      MoneyFormat.compact(Money.parse(cents, currency));

  static String currencyName(AppLocalizations l10n, String currency) =>
      switch (currency) {
        'USD' => l10n.expenseCurrencyUsd,
        'CDF' => l10n.expenseCurrencyCdf,
        _ => l10n.expenseCurrencyOther(currency),
      };

  /// Une ligne par devise, zéros compris : le repère « les deux devises de
  /// l'école » ne disparaît pas quand l'une est vide.
  static List<String> lines(Iterable<ExpenseStatsAmount> amounts) => [
    for (final a in amounts) money(a.amount, a.currency),
  ];

  /// Les montants non nuls, à la suite (« 120,00 $ · 80 000 FC ») ; le
  /// premier à zéro s'il n'y a rien.
  static String inline(List<ExpenseStatsAmount> amounts) {
    final shown = [
      for (final a in amounts)
        if (a.amount != 0) money(a.amount, a.currency),
    ];
    if (shown.isNotEmpty) return shown.join(' · ');
    return amounts.isEmpty ? '' : money(0, amounts.first.currency);
  }

  static List<ExpenseStatsAmount> of(
    List<ExpenseStatsCurrencyBlock> blocks,
    ExpenseStatsTally Function(ExpenseStatsCurrencyBlock block) pick,
  ) => [
    for (final block in blocks)
      (currency: block.currency, amount: pick(block).amount),
  ];

  /// Le libellé court du référentiel local, sinon celui du serveur.
  static String typeLabel(
    AppLocalizations l10n,
    ExpenseStatsTypeShare share,
    Map<String, ExpenseType> types,
  ) =>
      types[share.typeId]?.shortLabel ?? share.label ?? l10n.expenseTypeUnknown;

  /// « −12 » ou « +8 » : le signe toujours écrit.
  static String signed(int value) => value > 0 ? '+$value' : '$value';

  static String shortDay(BuildContext context, DateTime day) =>
      MaterialLocalizations.of(context).formatShortMonthDay(day);
}
