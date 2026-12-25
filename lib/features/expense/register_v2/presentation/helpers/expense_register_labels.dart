import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots et les montants du Registre v2.
abstract final class ExpenseRegisterLabels {
  static String amount(int cents, String currency) =>
      MoneyFormat.compact(Money(cents, currency));

  /// « 420 000 FC + 1 650 $ » : jamais additionnés ; « — » s'il n'y a rien.
  static String tallies(Map<String, ExpenseTally> byCurrency) {
    final parts = [
      for (final e in byCurrency.entries)
        if (e.value.count > 0) amount(e.value.amountInCents, e.key),
    ];
    return parts.isEmpty ? '—' : parts.join(' + ');
  }

  static String scope(AppLocalizations l10n, ExpenseRegisterScope scope) =>
      switch (scope) {
        ExpenseRegisterScope.today => l10n.depRegToday,
        ExpenseRegisterScope.week => l10n.depRegWeek,
        ExpenseRegisterScope.month => l10n.depRegMonth,
        ExpenseRegisterScope.year => l10n.depRegYear,
        ExpenseRegisterScope.custom => l10n.depRegCustom,
        ExpenseRegisterScope.all => l10n.depRegAllDates,
      };

  /// Les jours comptés, en toutes lettres : « septembre 2026 », « depuis le
  /// 1er août 2026 ».
  static String window(
    BuildContext context,
    ExpenseRegisterPeriod period,
    ExpenseDateRange? range,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (range == null) return l10n.depRegAllDates;
    final from = formatLongDay(range.from, l10n);
    return switch (period.scope) {
      ExpenseRegisterScope.today => from,
      ExpenseRegisterScope.month => MaterialLocalizations.of(
        context,
      ).formatMonthYear(range.from),
      ExpenseRegisterScope.year => l10n.depRegSince(from),
      _ => l10n.depRegRange(from, formatLongDay(range.to, l10n)),
    };
  }

  static String tile(AppLocalizations l10n, ExpenseTile tile) => switch (tile) {
    ExpenseTile.disbursed => l10n.depRegTileDisbursed,
    ExpenseTile.toPay => l10n.depRegTileToPay,
    ExpenseTile.pending => l10n.depRegTilePending,
    ExpenseTile.toVisa => l10n.depRegTileToVisa,
    ExpenseTile.flagged => l10n.depRegVisaFlagged,
  };

  static String visa(AppLocalizations l10n, ExpenseVisaFilter visa) =>
      switch (visa) {
        ExpenseVisaFilter.declared => l10n.depRegVisaDeclared,
        ExpenseVisaFilter.toVisa => l10n.depRegVisaToVisa,
        ExpenseVisaFilter.visaed => l10n.depRegVisaVisaed,
        ExpenseVisaFilter.flagged => l10n.depRegVisaFlagged,
      };

  static const statuses = [
    ExpenseStatus.pending,
    ExpenseStatus.approved,
    ExpenseStatus.paid,
    ExpenseStatus.refused,
    ExpenseStatus.retracted,
  ];
}
