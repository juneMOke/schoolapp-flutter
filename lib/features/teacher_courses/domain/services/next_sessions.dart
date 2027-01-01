import 'package:school_app_flutter/features/schedule/domain/entities/timetable_row.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_metrics.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';

/// La prochaine séance de chaque classe d'après l'emploi du temps, jours sans
/// cours sautés.
abstract final class NextSessions {
  /// Au-delà, des vacances : on ne promet plus rien.
  static const _days = 14;

  /// [now] : l'heure de l'école. [courses] : cours → sa classe.
  static Map<String, NextSession> of({
    required List<TimetableRow> rows,
    required Map<String, String> courses,
    required DateTime now,
    Set<String> closedDays = const {},
  }) {
    final next = <String, NextSession>{};
    final minute = now.hour * 60 + now.minute;
    final classes = courses.values.toSet();
    for (var i = 0; i < _days && next.length < classes.length; i++) {
      final day = DateTime(now.year, now.month, now.day + i);
      final weekday = CurrentSession.weekdayOf(day);
      if (weekday == null || closedDays.contains(CalendarDays.format(day))) {
        continue;
      }
      for (final row in rows) {
        final room = courses[row.cellFor(weekday)?.coursId];
        final range = MinuteRange.fromClocks(
          row.timeSlot.startTime,
          row.timeSlot.endTime,
        );
        if (room == null || range == null) continue;
        if (i == 0 && range.endMinute <= minute) continue;
        final start = DateTime(
          day.year,
          day.month,
          day.day,
          0,
          range.startMinute,
        );
        final known = next[room];
        if (known != null && !start.isBefore(known.start)) continue;
        next[room] = (
          start: start,
          ongoing: i == 0 && range.startMinute <= minute,
        );
      }
    }
    return next;
  }
}
