import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_metrics.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_marks.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_grid_marks.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La semaine montrée en consultation : ses dates, ses jours sans cours, et —
/// la semaine en cours seulement — aujourd'hui et l'instant présent.
class ShownWeek {
  final Map<Weekday, DateTime> dates;
  final Map<Weekday, ScheduleClosedDay> closedDays;

  /// `null` hors de la semaine en cours ou de l'année, et un jour sans cours.
  final Weekday? today;
  final int? clockMinute;
  final TimetableNow? now;

  /// Le jour ouvert en vue Jour.
  final Weekday selectedDay;

  const ShownWeek._({
    required this.dates,
    required this.closedDays,
    required this.today,
    required this.clockMinute,
    required this.now,
    required this.selectedDay,
  });

  factory ShownWeek.of({
    required ClassTimetableState state,
    required ClassTimetableView view,
    required DateTime monday,
    required DateTime thisWeek,
    required DateTime wallClock,
    required AppLocalizations l10n,
  }) {
    final closed = TimetableMarks.closedDays(state.calendar, l10n);
    final weekday =
        monday == thisWeek && !(state.calendar?.isOutOfYear(wallClock) ?? false)
        ? CurrentSession.weekdayOf(wallClock)
        : null;
    final today = closed.containsKey(weekday) ? null : weekday;
    final next = state.nextLessonDay;
    final nextHere = next != null && CalendarDays.mondayOf(next) == monday
        ? CurrentSession.weekdayOf(next)
        : null;
    return ShownWeek._(
      dates: {
        for (final day in Weekday.values)
          day: CalendarDays.addDays(monday, day.index),
      },
      closedDays: closed,
      today: today,
      clockMinute: today == null
          ? null
          : wallClock.hour * 60 + wallClock.minute,
      now: monday == thisWeek
          ? TimetableMarks.now(view, state.calendar, wallClock)
          : null,
      // Aujourd'hui, sinon le prochain jour de cours, sinon le premier jour
      // ouvert de la semaine.
      selectedDay:
          state.day ??
          weekday ??
          nextHere ??
          Weekday.values.where((d) => !closed.containsKey(d)).firstOrNull ??
          Weekday.mon,
    );
  }
}
