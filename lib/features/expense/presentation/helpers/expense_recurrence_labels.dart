import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_recurrence.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots d'une série : son rythme, ses jours, son retard.
abstract final class ExpenseRecurrenceLabels {
  static String rhythm(
    AppLocalizations l10n,
    ExpenseRecurrenceFrequency frequency,
  ) => switch (frequency) {
    ExpenseRecurrenceFrequency.monthly => l10n.depRecMonthly,
    ExpenseRecurrenceFrequency.quarterly => l10n.depRecQuarterly,
  };

  /// « 5 novembre 2026 ».
  static String day(BuildContext context, DateTime day) =>
      formatLongDay(day, AppLocalizations.of(context)!);

  /// « en retard de 51 jours », « aujourd'hui », « dans 3 jours ».
  static String distance(AppLocalizations l10n, DateTime due, DateTime today) {
    final days = DateTime.utc(
      due.year,
      due.month,
      due.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    if (days == 0) return l10n.depRecToday;
    return days < 0 ? l10n.depRecLate(-days) : l10n.depRecIn(days);
  }
}
