import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_actor.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope_options.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/repositories/school_calendar_repository.dart';

import 'fake_calendar_repository.dart';

/// Le jour de la maquette.
final kToday = DateTime(2026, 12, 27);

CalendarElement _n(
  String title,
  CalendarNature nature,
  DateTime start, [
  DateTime? end,
  CalendarScope scope = const SchoolScope(),
]) => CalendarElement(
  id: title,
  source: CalendarSource.national,
  nature: nature,
  title: title,
  startDate: start,
  endDate: end ?? start,
  scope: scope,
);

CalendarElement _p(
  int period,
  int? sub,
  DateTime start,
  DateTime end, {
  PeriodRhythm rhythm = PeriodRhythm.semester,
}) => CalendarElement(
  id: '${rhythm.wire}-$period-$sub',
  source: CalendarSource.national,
  nature: CalendarNature.period,
  title: sub == null ? 'Semestre $period' : 'Période',
  startDate: start,
  endDate: end,
  rhythm: rhythm,
  periodOrder: period,
  subPeriodOrder: sub,
  // Le serveur laisse remplacer tout élément, sauf les fériés.
  replaceable: true,
);

const _finalists = CatalogLevelScope(['HUM4']);

/// Le cadre 2026-2027 de la maquette : 21 éléments montrés, 23 en base.
final kNational = <CalendarElement>[
  _p(1, null, d(2026, 9, 7), d(2026, 12, 18)),
  _p(2, null, d(2027, 1, 11), d(2027, 6, 18)),
  _p(1, 1, d(2026, 9, 7), d(2026, 11, 6)),
  _p(1, 2, d(2026, 11, 9), d(2026, 12, 18)),
  _p(2, 1, d(2027, 1, 11), d(2027, 3, 26)),
  _p(2, 2, d(2027, 4, 5), d(2027, 6, 18)),
  _n(
    'Examens du 1er semestre',
    CalendarNature.exam,
    d(2026, 12, 21),
    d(2026, 12, 30),
  ),
  _n(
    'Examens blancs',
    CalendarNature.exam,
    d(2027, 5, 17),
    d(2027, 5, 20),
    _finalists,
  ),
  _n('TENAFEP', CalendarNature.exam, d(2027, 6, 15), d(2027, 6, 16)),
  _n(
    'Examens du 2e semestre',
    CalendarNature.exam,
    d(2027, 6, 21),
    d(2027, 7, 2),
  ),
  _n(
    "Examen d'État",
    CalendarNature.exam,
    d(2027, 6, 28),
    d(2027, 7, 2),
    _finalists,
  ),
  _n(
    'Vacances de Noël et Nouvel An',
    CalendarNature.holidayBreak,
    d(2026, 12, 31),
    d(2027, 1, 10),
  ),
  _n(
    'Congé de mi-semestre',
    CalendarNature.holidayBreak,
    d(2027, 3, 29),
    d(2027, 4, 4),
  ),
  _n(
    'Grandes vacances',
    CalendarNature.holidayBreak,
    d(2027, 7, 9),
    d(2027, 7, 31),
  ),
  _n('Noël', CalendarNature.publicHoliday, d(2026, 12, 25)),
  _n('Nouvel An', CalendarNature.publicHoliday, d(2027, 1, 1)),
  _n("Martyrs de l'indépendance", CalendarNature.publicHoliday, d(2027, 1, 4)),
  _n('Héros nationaux I', CalendarNature.publicHoliday, d(2027, 1, 16)),
  _n('Héros nationaux II', CalendarNature.publicHoliday, d(2027, 1, 17)),
  _n('Journée Simon Kimbangu', CalendarNature.publicHoliday, d(2027, 4, 6)),
  _n('Fête du Travail', CalendarNature.publicHoliday, d(2027, 5, 1)),
  _n('Libération', CalendarNature.publicHoliday, d(2027, 5, 17)),
  _n('Indépendance', CalendarNature.publicHoliday, d(2027, 6, 30)),
];

SchoolEventRecord event(
  String title,
  CalendarNature nature,
  DateTime start, [
  DateTime? end,
  bool toVerify = false,
]) => SchoolEventRecord(
  element: CalendarElement(
    id: title,
    source: CalendarSource.school,
    nature: nature,
    title: title,
    startDate: start,
    endDate: end ?? start,
    toVerify: toVerify,
    createdBy: const CalendarActor(name: 'Mme Test', role: 'ACADEMIC_ADMIN'),
  ),
  calendarId: 'cal-2026-2027',
  clientUpdatedAtMs: 1,
);

/// Les 10 événements de l'école ; [verify] en marque sept « à vérifier ».
List<SchoolEventRecord> schoolEvents({bool verify = false}) => [
  event(
    'Interrogations P1',
    CalendarNature.assessment,
    d(2026, 10, 26),
    d(2026, 11, 6),
    verify,
  ),
  event(
    'Interrogations P2',
    CalendarNature.assessment,
    d(2026, 12, 7),
    d(2026, 12, 18),
    verify,
  ),
  event(
    'Interrogations P3',
    CalendarNature.assessment,
    d(2027, 3, 15),
    d(2027, 3, 26),
    verify,
  ),
  event(
    'Interrogations P4',
    CalendarNature.assessment,
    d(2027, 6, 7),
    d(2027, 6, 18),
    verify,
  ),
  event(
    'Rentrée scolaire',
    CalendarNature.schoolLife,
    d(2026, 9, 7),
    null,
    verify,
  ),
  event(
    'Assemblée générale',
    CalendarNature.schoolLife,
    d(2026, 10, 17),
    null,
    verify,
  ),
  event(
    'Proclamation P1',
    CalendarNature.schoolLife,
    d(2026, 11, 13),
    null,
    verify,
  ),
  event('Journée culturelle', CalendarNature.schoolLife, d(2026, 11, 27)),
  event('Portes ouvertes', CalendarNature.schoolLife, d(2027, 2, 27)),
  event('Proclamation finale', CalendarNature.schoolLife, d(2027, 7, 8)),
];

/// L'école de la maquette : 2026-2027 seule, publiée ou en brouillon.
class Calendar2026Repository extends FakeCalendarRepository {
  final bool published;
  final bool hasFramework;
  final bool twoRhythms;
  int revision = 1;
  int refreshes = 0;

  /// Les réponses de « Publier », dans l'ordre.
  final publishResults = <Either<Failure, Unit>>[];
  int published_ = 0;

  Calendar2026Repository({
    this.published = true,
    this.hasFramework = true,
    this.twoRhythms = false,
    List<SchoolEventRecord>? events,
  }) {
    stored = events ?? schoolEvents();
  }

  /// Où en est un geste juste enregistré : reçu par le serveur, sauf avis
  /// contraire.
  RecordSyncState written = RecordSyncState.synced;

  @override
  Future<Either<Failure, Unit>> saveEvent({
    required String calendarId,
    required CalendarElement element,
  }) {
    stored = [
      for (final r in stored)
        if (r.element.id != element.id) r,
      SchoolEventRecord(
        element: element,
        calendarId: calendarId,
        clientUpdatedAtMs: 2,
        syncState: written,
      ),
    ];
    return super.saveEvent(calendarId: calendarId, element: element);
  }

  @override
  Future<Either<Failure, Unit>> deleteEvents({
    required String calendarId,
    required List<CalendarElement> elements,
  }) {
    final ids = {for (final e in elements) e.id};
    stored = [
      for (final r in stored)
        if (!ids.contains(r.element.id)) r,
    ];
    if (written == RecordSyncState.pending) pending += elements.length;
    return super.deleteEvents(calendarId: calendarId, elements: elements);
  }

  @override
  Future<Either<Failure, Unit>> deleteEvent({
    required String calendarId,
    required CalendarElement element,
  }) => deleteEvents(calendarId: calendarId, elements: [element]);

  SchoolCalendar get current => SchoolCalendar(
    id: 'cal-2026-2027',
    yearLabel: '2026-2027',
    status: published || published_ > 0
        ? CalendarStatus.published
        : CalendarStatus.draft,
    startDate: d(2026, 9, 7),
    endDate: d(2027, 7, 9),
    framework: hasFramework
        ? FrameworkState.integrated
        : FrameworkState.awaited,
    revision: revision,
    publishedAt: published ? d(2026, 8, 24) : null,
    publishedBy: published
        ? const CalendarActor(name: 'M. Test', role: 'DIRECTOR')
        : null,
    updatedAt: d(2026, 12, 24),
  );

  @override
  Future<CalendarLibrary> library() async => CalendarLibrary(
    calendars: [current],
    frameworks: [
      if (hasFramework)
        NationalFramework(
          id: 'f',
          yearLabel: '2026-2027',
          version: 1,
          startDate: d(2026, 9, 7),
          endDate: d(2027, 7, 9),
          items: [
            ...kNational,
            if (twoRhythms)
              for (final (i, (s, e)) in _trimesters.indexed)
                _p(i ~/ 2 + 1, i % 2 + 1, s, e, rhythm: PeriodRhythm.trimester),
            if (twoRhythms) ...rhythmItems,
          ],
          document: document,
        ),
    ],
  );

  /// Comme le cadre réel : examens, congés et vie de l'école écrits une fois
  /// par rythme (un par semestre, deux par trimestre).
  static final rhythmItems = [
    for (final (rhythm, count) in const [
      (PeriodRhythm.semester, 1),
      (PeriodRhythm.trimester, 2),
    ])
      for (var i = 0; i < count; i++)
        for (final nature in const [
          CalendarNature.exam,
          CalendarNature.holidayBreak,
          CalendarNature.schoolLife,
        ])
          CalendarElement(
            id: '${rhythm.wire}-${nature.wire}-$i',
            source: CalendarSource.national,
            nature: nature,
            title: '${rhythm.wire} ${nature.wire} $i',
            startDate: d(2027, 5, 24 + i),
            endDate: d(2027, 5, 24 + i),
            scope: RhythmScope(rhythm),
          ),
  ];

  static final _trimesters = [
    (d(2026, 9, 7), d(2026, 10, 23)),
    (d(2026, 10, 26), d(2026, 12, 11)),
    (d(2027, 1, 11), d(2027, 2, 12)),
    (d(2027, 2, 15), d(2027, 3, 26)),
    (d(2027, 4, 5), d(2027, 5, 14)),
    (d(2027, 5, 18), d(2027, 6, 25)),
  ];

  @override
  Future<CalendarScopeOptions> scopeOptions() async => CalendarScopeOptions(
    cycles: [
      const CalendarCycleOption(
        code: 'SEC',
        name: 'Secondaire',
        rhythm: PeriodRhythm.semester,
      ),
      if (twoRhythms) ...const [
        CalendarCycleOption(
          code: 'HUM',
          name: 'Humanités',
          rhythm: PeriodRhythm.semester,
        ),
        CalendarCycleOption(
          code: 'PRI',
          name: 'Primaire',
          rhythm: PeriodRhythm.trimester,
        ),
      ],
    ],
  );

  @override
  Future<Failure?> refresh() async {
    refreshes++;
    return null;
  }

  @override
  Future<Either<Failure, SchoolCalendar>> publish(
    SchoolCalendar calendar,
  ) async {
    final result = publishResults.isEmpty
        ? const Right<Failure, Unit>(unit)
        : publishResults.removeAt(0);
    return result.map((_) {
      published_++;
      return current;
    });
  }
}
