import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_event_dao.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_reference_dao.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_replacements.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Le jour fermé pour **toute l'école** (E13) : un jour férié ou des
/// vacances du calendrier **publié**, de portée « l'école ». Mon journal le
/// dit (« Pas de cours ») sans rien refuser — un rattrapage reste possible.
/// Un congé d'un seul cycle ne ferme pas la journée d'un enseignant qui a
/// cours ailleurs.
class SchoolClosedDayReader {
  final DatabaseExecutor _db;
  final String? Function() _schoolId;

  const SchoolClosedDayReader(this._db, {required String? Function() schoolId})
    : _schoolId = schoolId;

  static const _closing = [
    CalendarNature.publicHoliday,
    CalendarNature.holidayBreak,
  ];

  /// L'élément qui ferme [day] (jour civil), le férié avant les vacances ;
  /// `null` si l'école a cours, ou sans calendrier publié.
  Future<CalendarElement?> closingOf(DateTime day) async {
    final date = CalendarDays.of(day);
    final calendar = (await _published()).where(
      (c) => CalendarDays.within(date, c.startDate, c.endDate),
    );
    if (calendar.isEmpty) return null;
    final closings = await _closingsOf(calendar.first);
    for (final nature in _closing) {
      for (final e in closings) {
        if (e.nature == nature && e.covers(date)) return e;
      }
    }
    return null;
  }

  /// Tous les jours fermés des calendriers publiés, `yyyy-MM-dd` — la même
  /// règle que [closingOf], lue une fois pour compter une année entière.
  Future<Set<String>> closedDays() async {
    final days = <String>{};
    // Deux calendriers couvrent-ils un même jour, le premier fait foi, comme
    // pour [closingOf].
    final decided = <String>{};
    for (final calendar in await _published()) {
      final closings = await _closingsOf(calendar);
      final length = CalendarDays.between(calendar.startDate, calendar.endDate);
      for (var i = 0; i <= length; i++) {
        final day = CalendarDays.addDays(calendar.startDate, i);
        final key = CalendarDays.format(day);
        if (!decided.add(key)) continue;
        if (closings.any((e) => e.covers(day))) days.add(key);
      }
    }
    return days;
  }

  Future<List<SchoolCalendar>> _published() async => [
    for (final c in await CalendarReferenceDao(
      _db,
    ).calendars(_schoolId() ?? ''))
      if (c.isPublished) c,
  ];

  /// Les fériés et vacances de portée « l'école » de [calendar], éléments
  /// nationaux remplacés compris.
  Future<List<CalendarElement>> _closingsOf(SchoolCalendar calendar) async {
    final framework = (await CalendarReferenceDao(_db).frameworks(
      _schoolId() ?? '',
    )).where((f) => f.yearLabel == calendar.yearLabel).firstOrNull;
    final elements = CalendarReplacements.resolveForDisplay([
      ...?framework?.items,
      for (final e in await CalendarEventDao(_db).eventsOf(calendar.id))
        if (!e.isRejectedCreation) e.element,
    ]);
    return [
      for (final e in elements)
        if (_closing.contains(e.nature) && e.scope is SchoolScope) e,
    ];
  }
}
