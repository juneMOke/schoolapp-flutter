import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope_options.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/repositories/school_calendar_repository.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

SchoolCalendar calendar(
  String year,
  CalendarStatus status,
  DateTime s,
  DateTime e,
) => SchoolCalendar(
  id: 'cal-$year',
  yearLabel: year,
  status: status,
  startDate: s,
  endDate: e,
  framework: FrameworkState.integrated,
  revision: 3,
);

CalendarElement item(
  String id,
  CalendarNature nature, {
  PeriodRhythm? rhythm,
  bool national = true,
  bool toVerify = false,
}) => CalendarElement(
  id: id,
  source: national ? CalendarSource.national : CalendarSource.school,
  nature: nature,
  title: id,
  startDate: d(2026, 6, 1),
  endDate: d(2026, 6, 2),
  rhythm: rhythm,
  toVerify: toVerify,
);

class FakeCalendarRepository implements SchoolCalendarRepository {
  /// Des éléments nationaux en plus dans le cadre 2025-2026.
  var extraItems = <CalendarElement>[];

  /// Le document du ministère joint au cadre 2025-2026.
  FrameworkDocument? document;
  Either<Failure, PrintableDocument> documentResult = const Left(
    ServerFailure(),
  );

  /// Les rythmes dont le cadre 2025-2026 porte des périodes.
  var nationalRhythms = {...PeriodRhythm.values};
  final saved = <CalendarElement>[];
  final savedIn = <String>[];
  final deleted = <CalendarElement>[];
  var stored = <SchoolEventRecord>[
    SchoolEventRecord(
      element: item(
        'reunion',
        CalendarNature.schoolLife,
        national: false,
        toVerify: true,
      ),
      calendarId: 'cal-2025-2026',
      clientUpdatedAtMs: 1,
    ),
  ];

  @override
  Future<CalendarLibrary> library() async => CalendarLibrary(
    calendars: [
      calendar(
        '2025-2026',
        CalendarStatus.published,
        d(2025, 9, 1),
        d(2026, 7, 3),
      ),
      calendar('2026-2027', CalendarStatus.draft, d(2026, 9, 7), d(2027, 7, 2)),
    ],
    frameworks: [
      NationalFramework(
        id: 'f',
        yearLabel: '2025-2026',
        version: 1,
        startDate: d(2025, 9, 1),
        endDate: d(2026, 7, 3),
        items: [
          if (nationalRhythms.contains(PeriodRhythm.semester))
            item('p-s', CalendarNature.period, rhythm: PeriodRhythm.semester),
          if (nationalRhythms.contains(PeriodRhythm.trimester))
            item('p-t', CalendarNature.period, rhythm: PeriodRhythm.trimester),
          item('ferie', CalendarNature.publicHoliday),
          ...extraItems,
        ],
        document: document,
      ),
    ],
  );

  @override
  Future<CalendarScopeOptions> scopeOptions() async =>
      const CalendarScopeOptions(
        cycles: [
          CalendarCycleOption(
            code: 'PRI',
            name: 'Primaire',
            rhythm: PeriodRhythm.trimester,
          ),
          CalendarCycleOption(
            code: 'SEC',
            name: 'Secondaire',
            rhythm: PeriodRhythm.semester,
          ),
          CalendarCycleOption(
            code: 'HUM',
            name: 'Humanités',
            rhythm: PeriodRhythm.semester,
          ),
        ],
      );

  @override
  Future<List<SchoolEventRecord>> events(String calendarId) async => [
    for (final e in stored)
      if (e.calendarId == calendarId) e,
  ];

  @override
  Future<Either<Failure, Unit>> saveEvent({
    required String calendarId,
    required CalendarElement element,
  }) async {
    saved.add(element);
    savedIn.add(calendarId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteEvent({
    required String calendarId,
    required CalendarElement element,
  }) async {
    deleted.add(element);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteEvents({
    required String calendarId,
    required List<CalendarElement> elements,
  }) async {
    deleted.addAll(elements);
    return const Right(unit);
  }

  @override
  String newEventId() => 'new';

  /// L'envoi ou la descente qui finit en arrière-plan.
  final signal = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => signal.stream;

  int pending = 0;

  @override
  Future<int> pendingCount(String calendarId) async => pending;

  @override
  Future<List<SchoolEventRecord>> takeSuperseded(String calendarId) async =>
      const [];

  final deletedDrafts = <SchoolCalendar>[];
  Either<Failure, Unit> deleteDraftResult = const Right(unit);

  @override
  Future<Either<Failure, Unit>> deleteDraft(SchoolCalendar draft) async {
    if (deleteDraftResult.isRight()) deletedDrafts.add(draft);
    return deleteDraftResult;
  }

  /// Pourquoi le tirage échoue ; `null` : il réussit.
  Failure? refreshFailure;

  var orphans = <SchoolEventRecord>[];

  @override
  Future<List<SchoolEventRecord>> orphanedRefusals() async => orphans;

  @override
  Future<void> dismissOrphanedRefusals() async => orphans = [];

  @override
  Future<Failure?> refresh() async => refreshFailure;

  @override
  Future<Either<Failure, List<({String yearLabel, FrameworkState framework})>>>
  creatableYears() async => const Right([]);

  @override
  Future<Either<Failure, SchoolCalendar>> create(
    String yearLabel, {
    String? id,
  }) async => Right(
    calendar(yearLabel, CalendarStatus.draft, d(2027, 9, 6), d(2028, 7, 31)),
  );

  @override
  Future<Either<Failure, SchoolCalendar>> duplicate({
    required SchoolCalendar source,
    required List<CalendarNature> natures,
    String? targetId,
  }) async => const Left(ServerFailure());

  @override
  Future<Either<Failure, SchoolCalendar>> publish(
    SchoolCalendar calendar,
  ) async => const Left(ServerFailure());

  final documentYears = <String>[];

  @override
  Future<Either<Failure, PrintableDocument>> frameworkDocument(
    String yearLabel,
  ) async {
    documentYears.add(yearLabel);
    return documentResult;
  }
}
