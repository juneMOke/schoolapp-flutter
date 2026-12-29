import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/services/lessons_resumption.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_event_dao.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_reference_dao.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_replacements.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/days_between.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Une semaine datée vue d'une classe : ses jours (A15, la même fonction
/// `DaysBetween` que le serveur), et l'année publiée qui la couvre.
class ClassCalendarWeek {
  final List<CalendarDay> days;

  /// Le calendrier publié qui couvre la semaine, `null` hors année (R20).
  final SchoolCalendar? calendar;

  /// La rentrée la plus proche à venir, pour « Hors année scolaire · rentrée
  /// le … ».
  final DateTime? nextStart;

  /// L'école a au moins un calendrier publié : sans aucun, on ne sait rien de
  /// l'année, et aucun jour n'est dit « hors année ».
  final bool schoolHasCalendar;

  const ClassCalendarWeek({
    required this.days,
    this.calendar,
    this.nextStart,
    this.schoolHasCalendar = false,
  });

  /// [day] tombe-t-il hors de l'année scolaire (vacances d'été, jours d'avant
  /// la rentrée) ?
  bool isOutOfYear(DateTime day) {
    final date = DateTime.utc(day.year, day.month, day.day);
    final year = calendar;
    return year == null
        ? schoolHasCalendar
        : date.isBefore(year.startDate) || date.isAfter(year.endDate);
  }
}

/// Le retour des cours d'une classe : le lundi de la semaine de reprise, et le
/// prochain jour de cours après aujourd'hui.
class LessonsReturn {
  final DateTime? week;
  final DateTime? nextDay;

  const LessonsReturn({this.week, this.nextDay});
}

/// Lit le calendrier **publié** de l'école pour une classe (R18 du calendrier :
/// un brouillon n'est jamais vu ailleurs).
class ClassCalendarReader {
  final DatabaseExecutor _db;
  final String? Function() _schoolId;

  const ClassCalendarReader(this._db, {required String? Function() schoolId})
    : _schoolId = schoolId;

  Future<ClassCalendarWeek> week(
    TimetableClassOption classroom,
    DateTime monday,
    DateTime sunday,
  ) async {
    SchoolCalendar? covering;
    DateTime? nextStart;
    final published = await _published();
    for (final c in published) {
      if (!c.endDate.isBefore(monday) && !c.startDate.isAfter(sunday)) {
        covering = c;
      }
      if (c.startDate.isAfter(sunday) &&
          (nextStart == null || c.startDate.isBefore(nextStart))) {
        nextStart = c.startDate;
      }
    }
    if (covering == null) {
      return ClassCalendarWeek(
        days: const [],
        nextStart: nextStart,
        schoolHasCalendar: published.isNotEmpty,
      );
    }
    return ClassCalendarWeek(
      days: await _days(covering, classroom, monday, sunday),
      calendar: covering,
      nextStart: nextStart,
      schoolHasCalendar: true,
    );
  }

  /// La semaine et le prochain jour (après aujourd'hui) où les cours de la
  /// classe reprennent (contrat F6), cherchés dans l'année en vigueur puis dans
  /// les suivantes : en fin d'année, la reprise est à la rentrée. `null` sans
  /// calendrier publié ou sans séance à venir.
  Future<LessonsReturn?> resumption(
    TimetableClassOption classroom, {
    required DateTime today,
    required Set<Weekday> lessonDays,
  }) async {
    if (lessonDays.isEmpty) return null;
    final monday = CalendarDays.mondayOf(today);
    final upcoming = [
      for (final c in await _published())
        if (!c.endDate.isBefore(monday)) c,
    ]..sort((a, b) => a.startDate.compareTo(b.startDate));
    final tomorrow = CalendarDays.addDays(
      DateTime.utc(today.year, today.month, today.day),
      1,
    );
    DateTime? week;
    DateTime? nextDay;
    for (final year in upcoming) {
      final days = await _days(
        year,
        classroom,
        year.startDate.isAfter(monday) ? year.startDate : monday,
        year.endDate,
      );
      week ??= LessonsResumption.weekOf(
        today: today,
        days: days,
        lessonDays: lessonDays,
      );
      nextDay ??= LessonsResumption.nextLessonDay(
        from: tomorrow,
        days: days,
        lessonDays: lessonDays,
      );
      if (week != null && nextDay != null) break;
    }
    return week == null ? null : LessonsReturn(week: week, nextDay: nextDay);
  }

  Future<List<SchoolCalendar>> _published() async => [
    for (final c in await CalendarReferenceDao(
      _db,
    ).calendars(_schoolId() ?? ''))
      if (c.isPublished) c,
  ];

  Future<List<CalendarDay>> _days(
    SchoolCalendar calendar,
    TimetableClassOption classroom,
    DateTime from,
    DateTime to,
  ) async {
    final framework = (await CalendarReferenceDao(_db).frameworks(
      _schoolId() ?? '',
    )).where((f) => f.yearLabel == calendar.yearLabel).firstOrNull;
    final events = await CalendarEventDao(_db).eventsOf(calendar.id);
    return DaysBetween.compute(
      from: from,
      to: to,
      classroom: ClassroomScopeKey(
        cycleCode: classroom.cycleCode,
        levelCode: classroom.levelCode,
        rhythm: PeriodRhythm.fromWire(classroom.periodType),
        catalogLevelCode: classroom.catalogLevelCode,
      ),
      // Un événement refusé à sa création n'a pas cours (montré en erreur
      // dans le calendrier, jamais compté dans une semaine de classe) ; une
      // modification refusée laisse la version acceptée vivante côté serveur.
      elements: CalendarReplacements.resolveForDisplay([
        ...?framework?.items,
        for (final e in events)
          if (!e.isRejectedCreation) e.element,
      ]),
    );
  }
}
