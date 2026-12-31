import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_metrics.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/bloc/teacher_week_state.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/teacher_week.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_marks.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_grid_marks.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_nature_style.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les marques de la semaine d'un professeur : jours fermés, séances
/// suspendues, séance en cours. [wallClock] : l'heure de l'école.
abstract final class TeacherMarks {
  static ScheduleGridMarks of(
    TeacherWeekState state,
    AppLocalizations l10n, {
    required DateTime wallClock,
  }) {
    final week = state.shown;
    if (week == null) return ScheduleGridMarks.none;
    final closed = <Weekday, ScheduleClosedDay>{};
    final suspended = <String, String>{};
    for (final day in week.timetable.days) {
      if (week.isClosed(day)) {
        closed[day] = _closedDay(week, day, l10n);
        continue;
      }
      for (final cell in week.sessionsOn(day)) {
        if (!week.isSuspended(cell, day)) continue;
        final element = TimetableMarks.closingElement(
          week.closingOf(cell.classroomId, day),
        );
        suspended[cell.sessionId] = element == null
            ? l10n.classTimetableOutOfYear
            : _reason(element, l10n);
      }
    }
    return ScheduleGridMarks(
      closedDays: closed,
      suspended: suspended,
      currentSessionId: _current(state, week, closed, suspended, wallClock),
    );
  }

  static ScheduleClosedDay _closedDay(
    TeacherWeek week,
    Weekday day,
    AppLocalizations l10n,
  ) {
    final held = week.sessionsOn(day).map((c) => c.classroomId);
    final element = TimetableMarks.closingElement([
      for (final id in held.isEmpty ? week.calendars.keys : held)
        ...week.closingOf(id, day),
    ]);
    if (element == null) {
      return ScheduleClosedDay(
        header: l10n.classTimetableOutOfYear,
        period: l10n.classTimetableOutOfYear,
      );
    }
    return ScheduleClosedDay(
      header: l10n.classTimetablePeriodKind(element.nature.wire),
      period: element.title,
      tone: element.nature.tone.tone,
      icon: element.nature.tone.icon,
      short: l10n.agdTtClosedShort(element.nature.wire),
    );
  }

  static String _reason(CalendarElement element, AppLocalizations l10n) =>
      '${l10n.classTimetablePeriodKind(element.nature.wire)} · '
      '${element.title}';

  static String? _current(
    TeacherWeekState state,
    TeacherWeek week,
    Map<Weekday, ScheduleClosedDay> closed,
    Map<String, String> suspended,
    DateTime wallClock,
  ) {
    final today = state.todayWeekday;
    if (today == null || closed.containsKey(today)) return null;
    return CurrentSession.at(
      minuteOfDay: wallClock.hour * 60 + wallClock.minute,
      sessions: [
        for (final row in week.timetable.rows)
          if (row.cellFor(today) case final cell?
              when !suspended.containsKey(cell.sessionId))
            if (MinuteRange.fromClocks(
                  row.timeSlot.startTime,
                  row.timeSlot.endTime,
                )
                case final range?)
              DaySession(id: cell.sessionId, range: range),
      ],
    ).current?.id;
  }
}
