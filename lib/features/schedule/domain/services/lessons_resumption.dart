import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/days_between.dart';

/// La reprise des cours (contrat F6) : la semaine que l'emploi du temps d'une
/// classe ouvre par défaut.
class LessonsResumption {
  const LessonsResumption._();

  /// Le lundi de la première semaine, à partir de celle de [today], qui a au
  /// moins un jour non suspendu où la classe a une séance ([lessonDays]).
  ///
  /// [days] : les jours de l'année scolaire vus de la classe, congés, fériés
  /// et examens résolus. Un jour absent de la liste est hors de l'année : il ne
  /// compte pas. `null` si aucune semaine ne convient.
  static DateTime? weekOf({
    required DateTime today,
    required Iterable<CalendarDay> days,
    required Set<Weekday> lessonDays,
  }) {
    final first = nextLessonDay(
      from: CalendarDays.mondayOf(today),
      days: days,
      lessonDays: lessonDays,
    );
    return first == null ? null : CalendarDays.mondayOf(first);
  }

  /// Le premier jour à partir de [from] où la classe a cours : une séance ce
  /// jour de semaine, et des cours non suspendus.
  static DateTime? nextLessonDay({
    required DateTime from,
    required Iterable<CalendarDay> days,
    required Set<Weekday> lessonDays,
  }) {
    final weekdays = {
      for (final day in lessonDays) day.index + DateTime.monday,
    };
    DateTime? first;
    for (final day in days) {
      if (day.date.isBefore(from) ||
          day.lessonsSuspended ||
          !weekdays.contains(day.date.weekday)) {
        continue;
      }
      if (first == null || day.date.isBefore(first)) first = day.date;
    }
    return first;
  }
}
