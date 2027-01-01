import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_event_dao.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_reference_dao.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_closed_days.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_replacements.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/school_year_label.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les jours où l'école n'a cours pour **aucun** cycle, d'après le calendrier
/// **publié** : une seule règle ([CalendarClosedDays]) pour le registre du
/// personnel ([closedDays]) et pour Mon journal ([closingOf]).
///
/// Mon journal le dit (« Pas de cours », E13) sans rien refuser — un
/// rattrapage reste possible. Un congé d'un seul cycle ne ferme pas la journée
/// d'un enseignant qui a cours ailleurs.
class SchoolClosedDayReader {
  final DatabaseExecutor _db;
  final String? Function() _schoolId;

  const SchoolClosedDayReader(this._db, {required String? Function() schoolId})
    : _schoolId = schoolId;

  /// Ce qui ferme [day] (jour civil), les fériés avant les congés ; vide si
  /// un cycle a cours, ou sans calendrier publié.
  Future<List<CalendarElement>> closingOf(DateTime day) async {
    final date = CalendarDays.of(day);
    final calendar = (await _published())
        .where((c) => CalendarDays.within(date, c.startDate, c.endDate))
        .firstOrNull;
    if (calendar == null) return const [];
    final year = (await _years())
        .where(
          (y) =>
              y.label == calendar.yearLabel &&
              CalendarDays.within(date, y.start, y.end),
        )
        .firstOrNull;
    return CalendarClosedDays.closingOf(
      date,
      elements: await _elementsOf(calendar),
      cycles: year == null ? const [] : await _cyclesOf(year.id),
    );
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
