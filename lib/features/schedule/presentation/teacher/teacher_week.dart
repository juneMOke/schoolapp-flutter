import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_cell.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekly_timetable.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/days_between.dart';

/// La semaine type d'un professeur posée sur une semaine datée.
///
/// Chaque séance se juge avec le calendrier **de sa classe** : un congé ou un
/// examen d'un cycle ne suspend pas les cours du professeur dans un autre.
class TeacherWeek {
  final WeeklyTimetable timetable;
  final DateTime monday;

  /// classe → sa semaine au calendrier publié. Une classe absente : on ne sait
  /// rien, ses séances ont lieu.
  final Map<String, ClassCalendarWeek> calendars;

  const TeacherWeek({
    required this.timetable,
    required this.monday,
    this.calendars = const {},
  });

  DateTime dateOf(Weekday day) => CalendarDays.addDays(monday, day.index);

  Map<Weekday, DateTime> get dates => {
    for (final day in Weekday.values) day: dateOf(day),
  };

  bool get hasSessions =>
      timetable.rows.any((r) => r.cells.values.any((c) => c != null));

  /// Le premier jour de cours de la semaine après [day].
  DateTime? nextLessonDay(Weekday day) => Weekday.values
      .where(
        (d) => d.index > day.index && sessionsOn(d).isNotEmpty && !isClosed(d),
      )
      .map(dateOf)
      .firstOrNull;

  /// Les séances de [day], dans l'ordre des créneaux.
  List<TimetableCell> sessionsOn(Weekday day) => [
    for (final row in timetable.rows) ?row.cellFor(day),
  ];

  bool isSuspended(TimetableCell cell, Weekday day) =>
      _closes(cell.classroomId, dateOf(day));

  bool _closes(String classroomId, DateTime date) {
    final week = calendars[classroomId];
    if (week == null) return false;
    return week.isOutOfYear(date) ||
        (_dayOf(week, date)?.lessonsSuspended ?? false);
  }

  static CalendarDay? _dayOf(ClassCalendarWeek week, DateTime date) =>
      week.days.where((d) => d.date == date).firstOrNull;

  /// Aucun cours ce jour-là : toutes les séances du jour sont suspendues. Un
  /// jour sans séance se juge sur toutes les classes du professeur.
  bool isClosed(Weekday day) {
    final date = dateOf(day);
    final held = {for (final c in sessionsOn(day)) c.classroomId};
    final classes = held.isEmpty ? calendars.keys.toSet() : held;
    return classes.isNotEmpty && classes.every((id) => _closes(id, date));
  }

  /// Ce qui suspend les cours de [classroomId] ce jour-là ; vide hors de
  /// l'année scolaire.
  List<CalendarElement> closingOf(String classroomId, Weekday day) {
    final week = calendars[classroomId];
    return week == null
        ? const []
        : _dayOf(week, dateOf(day))?.elements ?? const [];
  }

  bool isOutOfYear(Weekday day) =>
      calendars.isNotEmpty &&
      calendars.values.every((w) => w.isOutOfYear(dateOf(day)));

  /// Les séances suspendues de la semaine, par identifiant : une séance
  /// n'occupe qu'un jour de la semaine type.
  Set<String> get suspendedSessions => {
    for (final day in timetable.days)
      for (final cell in sessionsOn(day))
        if (isSuspended(cell, day)) cell.sessionId,
  };

  /// La semaine sans ses séances suspendues : ce que l'on compte.
  WeeklyTimetable get held {
    final suspended = suspendedSessions;
    if (suspended.isEmpty) return timetable;
    return WeeklyTimetable(
      academicYearId: timetable.academicYearId,
      teacherId: timetable.teacherId,
      classroomId: timetable.classroomId,
      days: timetable.days,
      rows: [for (final row in timetable.rows) row.without(suspended)],
    );
  }
}
