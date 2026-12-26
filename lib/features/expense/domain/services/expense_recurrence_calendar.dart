import 'package:school_app_flutter/features/expense/domain/entities/expense_recurrence.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';

/// Une dépense de la série, réduite à ce que la règle lit.
typedef ExpenseRecurrenceEntry = ({
  DateTime dueDate,
  ExpenseStatus status,
  bool deleted,
});

/// La règle des échéances, la même que le serveur
/// (`recurrence-vectors.json`). Des jours, jamais des instants.
abstract final class ExpenseRecurrenceCalendar {
  /// Une échéance s'annonce dix jours avant.
  static const int announceDays = 10;

  /// La [n]ᵉ échéance après [anchor], ramenée à la fin du mois si le jour n'y
  /// existe pas : 31/01, 28/02, 31/03.
  static DateTime dueAt(
    DateTime anchor,
    ExpenseRecurrenceFrequency frequency,
    int n,
  ) {
    final month = anchor.month + n * frequency.months;
    final last = DateTime(anchor.year, month + 1, 0).day;
    return DateTime(anchor.year, month, anchor.day < last ? anchor.day : last);
  }

  /// [date] est-elle une échéance de la série ? L'origine n'en est pas une.
  static bool isDue(
    DateTime anchor,
    ExpenseRecurrenceFrequency frequency,
    DateTime date,
  ) {
    final months = (date.year - anchor.year) * 12 + date.month - anchor.month;
    if (months <= 0 || months % frequency.months != 0) return false;
    return dueAt(anchor, frequency, months ~/ frequency.months) == date;
  }

  /// Une dépense refusée compte encore ; reprise ou supprimée, elle libère
  /// son échéance.
  static bool handles(ExpenseRecurrenceEntry entry) =>
      !entry.deleted && entry.status != ExpenseStatus.retracted;

  /// En vigueur : elle fait vivre la série, et sait la préremplir.
  static bool sustains(ExpenseRecurrenceEntry entry) =>
      !entry.deleted &&
      (entry.status == ExpenseStatus.pending ||
          entry.status == ExpenseStatus.approved ||
          entry.status == ExpenseStatus.paid);

  /// La plus ancienne échéance à traiter, à partir de [from] ; `null` quand
  /// la série est arrêtée ou se tait.
  ///
  /// Le poste part de l'échéance que le serveur annonce : lui seul connaît
  /// tous les sauts.
  static DateTime? nextDue({
    required DateTime anchor,
    required ExpenseRecurrenceFrequency frequency,
    required bool stopped,
    required Iterable<ExpenseRecurrenceEntry> entries,
    Set<DateTime> skipped = const {},
    DateTime? from,
  }) {
    if (stopped || !entries.any(sustains)) return null;
    final handled = {
      ...skipped,
      for (final entry in entries)
        if (handles(entry)) entry.dueDate,
    };
    // Fini : chaque tour écarte une date de [handled], ou dépasse [from].
    for (var n = 1; ; n++) {
      final due = dueAt(anchor, frequency, n);
      if (from != null && due.isBefore(from)) continue;
      if (!handled.contains(due)) return due;
    }
  }

  static bool isAnnounced(DateTime? next, DateTime today) =>
      next != null &&
      !next.isAfter(
        DateTime(today.year, today.month, today.day + announceDays),
      );
}
