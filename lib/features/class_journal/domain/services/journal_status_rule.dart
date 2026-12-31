import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_entry.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_status.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_fill_rule.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';

/// Une séance par rapport à l'heure de l'école.
enum JournalPhase { before, during, after }

/// Le statut d'une séance, dérivé de son entrée, de sa date et de l'heure.
///
/// Un refus du serveur prime : la saisie reste lisible, mais elle est à
/// corriger. Une saisie pas encore envoyée compte déjà.
abstract final class JournalStatusRule {
  /// [date] est un jour civil (minuit) ; [now], l'heure murale de l'école.
  static JournalStatus of(
    JournalEntry? entry, {
    required DateTime date,
    required DateTime now,
    TimeSlot? slot,
    JournalFillRule rule = const JournalFillRule(),
  }) {
    if (entry != null && entry.isRejected) return JournalStatus.rejected;
    final phase = phaseOf(date, now: now, slot: slot);
    final fill = entry == null
        ? JournalFill.empty
        : rule.of(entry.fields, chapitreId: entry.chapitreId, date: date);
    return switch (fill) {
      JournalFill.filled when phase == JournalPhase.before =>
        JournalStatus.prepared,
      JournalFill.filled => JournalStatus.filled,
      JournalFill.inProgress => JournalStatus.inProgress,
      JournalFill.empty => switch (phase) {
        JournalPhase.before => JournalStatus.toPrepare,
        JournalPhase.during => JournalStatus.inProgress,
        JournalPhase.after => JournalStatus.missing,
      },
    };
  }

  /// Sans créneau lisible, la séance n'est passée que le lendemain.
  static JournalPhase phaseOf(
    DateTime date, {
    required DateTime now,
    TimeSlot? slot,
  }) {
    final days = CalendarDays.between(now, date);
    if (days != 0) return days < 0 ? JournalPhase.after : JournalPhase.before;
    final range = MinuteRange.fromClocks(slot?.startTime, slot?.endTime);
    final minute = now.hour * 60 + now.minute;
    if (range == null || minute < range.startMinute) return JournalPhase.before;
    return minute < range.endMinute ? JournalPhase.during : JournalPhase.after;
  }
}
