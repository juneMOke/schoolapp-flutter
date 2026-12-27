import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_event_dao.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_reference_dao.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_closed_days.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_replacements.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/school_year_label.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Le jour fermé pour **toute l'école** (E13) : un jour férié ou des
/// vacances du calendrier **publié**, de portée « l'école ». Mon journal le
/// dit (« Pas de cours ») sans rien refuser — un rattrapage reste possible.
/// Un congé d'un seul cycle ne ferme pas la journée d'un enseignant qui a
/// cours ailleurs.
///
/// Le registre du personnel ferme **aussi** les jours où chaque cycle est en
/// congé ([closedDays]) ; Mon journal garde la portée « l'école » seule
/// ([closingOf]).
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

  /// Tous les jours des années scolaires où aucun cycle n'a cours
  /// ([CalendarClosedDays]), `yyyy-MM-dd`. Une année sans calendrier publié
  /// n'a aucun jour fermé.
  ///
  /// On part des années, pas des calendriers : les jours lus sont ceux que le
  /// registre compte, comme côté serveur.
  Future<Set<String>> closedDays() async {
    final published = await _published();
    if (published.isEmpty) return const {};
    final days = <String>{};
    for (final year in await _years()) {
      final calendar = published
          .where((c) => c.yearLabel == year.label)
          .firstOrNull;
      if (calendar == null) continue;
      final elements = await _elementsOf(calendar);
      final cycles = await _cyclesOf(year.id);
      final length = CalendarDays.between(year.start, year.end);
      for (var i = 0; i <= length; i++) {
        final day = CalendarDays.addDays(year.start, i);
        if (CalendarClosedDays.closes(
          day,
          elements: elements,
          cycles: cycles,
        )) {
          days.add(CalendarDays.format(day));
        }
      }
    }
    return days;
  }

  Future<List<({String id, String label, DateTime start, DateTime end})>>
  _years() async {
    final rows = await _db.query(
      'ref_academic_years',
      columns: ['id', 'name', 'start_date', 'end_date'],
      where: 'school_id = ?',
      whereArgs: [_schoolId() ?? ''],
    );
    return [
      for (final row in rows)
        if ((_day(row['start_date']), _day(row['end_date'])) case (
          final start?,
          final end?,
        ))
          (
            id: row['id']! as String,
            label: SchoolYearLabel.of(
              name: row['name'] as String? ?? '',
              start: start,
            ),
            start: start,
            end: end,
          ),
    ];
  }

  static DateTime? _day(Object? value) => value is String && value.length >= 10
      ? CalendarDays.tryParse(value.substring(0, 10))
      : null;

  Future<List<SchoolCalendar>> _published() async => [
    for (final c in await CalendarReferenceDao(
      _db,
    ).calendars(_schoolId() ?? ''))
      if (c.isPublished) c,
  ];

  /// Les fériés et vacances de portée « l'école » de [calendar].
  Future<List<CalendarElement>> _closingsOf(SchoolCalendar calendar) async => [
    for (final e in await _elementsOf(calendar))
      if (_closing.contains(e.nature) && e.scope is SchoolScope) e,
  ];

  /// Les cycles de l'année [yearId]. Le référentiel les apporte avec leur
  /// année : toute année dont la tablette compte les jours a les siens.
  Future<List<CalendarCycle>> _cyclesOf(String yearId) async {
    final rows = await _db.query(
      'ref_school_level_groups',
      columns: ['code', 'period_type'],
      where: 'academic_year_id = ?',
      whereArgs: [yearId],
    );
    return [
      for (final row in rows)
        (
          code: row['code']! as String,
          rhythm: PeriodRhythm.fromWire(row['period_type'] as String?),
        ),
    ];
  }

  /// Le calendrier affiché de l'année, éléments nationaux remplacés compris.
  Future<List<CalendarElement>> _elementsOf(SchoolCalendar calendar) async {
    final framework = (await CalendarReferenceDao(_db).frameworks(
      _schoolId() ?? '',
    )).where((f) => f.yearLabel == calendar.yearLabel).firstOrNull;
    return CalendarReplacements.resolveForDisplay([
      ...?framework?.items,
      for (final e in await CalendarEventDao(_db).eventsOf(calendar.id))
        if (!e.isRejectedCreation) e.element,
    ]);
  }
}
