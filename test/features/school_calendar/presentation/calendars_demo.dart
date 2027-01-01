import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';

import 'package:school_app_flutter/features/school_calendar/domain/repositories/school_calendar_repository.dart';
import 'fake_calendar_repository.dart';

/// Les données de la maquette : 2026-2027 en vigueur, 2027-2028 en
/// préparation, trois archives, au dimanche 27 décembre 2026.
class DemoCalendars extends FakeCalendarRepository {
  final calls = <String>[];
  List<SchoolCalendar> calendars = [
    _calendar(
      '2026-2027',
      d(2026, 9, 7),
      d(2027, 7, 9),
      published: d(2026, 8, 24),
    ),
    _calendar(
      '2027-2028',
      d(2027, 9, 6),
      d(2028, 7, 7),
      updated: d(2026, 12, 24),
    ),
    _calendar(
      '2025-2026',
      d(2025, 9, 1),
      d(2026, 7, 3),
      published: d(2025, 8, 25),
    ),
    _calendar(
      '2024-2025',
      d(2024, 9, 2),
      d(2025, 7, 4),
      published: d(2024, 8, 26),
    ),
    _calendar(
      '2023-2024',
      d(2023, 9, 4),
      d(2024, 7, 5),
      published: d(2023, 8, 28),
    ),
  ];

  List<({String yearLabel, FrameworkState framework})> years = const [
    (yearLabel: '2028-2029', framework: FrameworkState.awaited),
  ];
  Failure? createFailure;

  static SchoolCalendar _calendar(
    String year,
    DateTime start,
    DateTime end, {
    DateTime? published,
    DateTime? updated,
  }) => SchoolCalendar(
    id: 'cal-$year',
    yearLabel: year,
    status: published == null ? CalendarStatus.draft : CalendarStatus.published,
    startDate: start,
    endDate: end,
    framework: published == null
        ? FrameworkState.awaited
        : FrameworkState.integrated,
    publishedAt: published,
    updatedAt: updated,
    revision: 3,
  );

  /// 2026-2027 pas encore publié, alors que l'année a commencé.
  static SchoolCalendar draftOfThisYear() => _calendar(
    '2026-2027',
    d(2026, 9, 7),
    d(2027, 7, 9),
    updated: d(2026, 12, 24),
  );

  static CalendarElement element(
    String title,
    CalendarNature nature,
    DateTime start,
    DateTime end, {
    bool national = true,
    bool toVerify = false,
    (int, int)? period,
  }) => CalendarElement(
    id: '$title-${start.toIso8601String()}',
    source: national ? CalendarSource.national : CalendarSource.school,
    nature: nature,
    title: title,
    startDate: start,
    endDate: end,
    toVerify: toVerify,
    rhythm: period == null ? null : PeriodRhythm.semester,
    periodOrder: period?.$1,
    subPeriodOrder: period?.$2,
  );

  static final exams = element(
    'Examens du 1er semestre',
    CalendarNature.exam,
    d(2026, 12, 21),
    d(2026, 12, 30),
  );

  static final national = [
    element(
      'P2',
      CalendarNature.period,
      d(2026, 11, 9),
      d(2026, 12, 18),
      period: (1, 2),
    ),
    element(
      'P3',
      CalendarNature.period,
      d(2027, 1, 11),
      d(2027, 3, 26),
      period: (2, 1),
    ),
    // Dans le désordre : la frise les range.
    element(
      'Nouvel An',
      CalendarNature.publicHoliday,
      d(2027, 1, 1),
      d(2027, 1, 1),
    ),
    exams,
    element(
      'Vacances de Noël et Nouvel An',
      CalendarNature.holidayBreak,
      d(2026, 12, 31),
      d(2027, 1, 10),
    ),
    element(
      "Martyrs de l'indépendance",
      CalendarNature.publicHoliday,
      d(2027, 1, 4),
      d(2027, 1, 4),
    ),
    element(
      'Héros nationaux',
      CalendarNature.publicHoliday,
      d(2027, 1, 16),
      d(2027, 1, 16),
    ),
  ];

  @override
  List<SchoolEventRecord> get stored => [
    for (final (i, nature) in const [
      CalendarNature.assessment,
      CalendarNature.assessment,
      CalendarNature.assessment,
      CalendarNature.assessment,
      CalendarNature.exam,
      CalendarNature.schoolLife,
      CalendarNature.schoolLife,
      CalendarNature.schoolLife,
      CalendarNature.schoolLife,
      CalendarNature.schoolLife,
    ].indexed)
      for (final c in calendars)
        SchoolEventRecord(
          element: element(
            'Événement ${c.yearLabel} $i',
            nature,
            c.startDate.add(Duration(days: 7 * i)),
            c.startDate.add(Duration(days: 7 * i)),
            national: false,
            toVerify: c.yearLabel == '2027-2028' && i < 7,
          ),
          calendarId: c.id,
          clientUpdatedAtMs: 1,
        ),
  ];

  bool partial = false;

  @override
  Future<CalendarLibrary> library() async => CalendarLibrary(
    partial: partial,
    calendars: calendars,
    frameworks: [
      if (calendars.isNotEmpty)
        NationalFramework(
          id: 'f',
          yearLabel: '2026-2027',
          version: 1,
          startDate: d(2026, 9, 7),
          endDate: d(2027, 7, 9),
          items: national,
        ),
    ],
  );

  @override
  Future<Either<Failure, List<({String yearLabel, FrameworkState framework})>>>
  creatableYears() async => Right(years);

  @override
  Future<Either<Failure, SchoolCalendar>> create(
    String yearLabel, {
    String? id,
  }) async {
    calls.add('create $yearLabel');
    if (createFailure case final f?) return Left(f);
    return Right(_added(yearLabel));
  }

  @override
  Future<Either<Failure, SchoolCalendar>> duplicate({
    required SchoolCalendar source,
    required List<CalendarNature> natures,
    String? targetId,
  }) async {
    calls.add('duplicate ${source.yearLabel} ${natures.length}');
    return Right(_added(source.nextYearLabel!));
  }

  SchoolCalendar _added(String year) {
    final first = int.parse(year.substring(0, 4));
    final c = _calendar(year, d(first, 9, 6), d(first + 1, 7, 7));
    calendars = [...calendars, c];
    return c;
  }

  @override
  Future<Either<Failure, Unit>> deleteDraft(SchoolCalendar draft) async {
    final result = await super.deleteDraft(draft);
    if (result.isRight()) {
      calendars = [
        for (final c in calendars)
          if (c.id != draft.id) c,
      ];
    }
    return result;
  }

  Future<SchoolCalendarCubit> cubit({
    DateTime? today,
    bool pull = false,
  }) async {
    final c = SchoolCalendarCubit(
      this,
      schoolToday: () => today ?? DateTime(2026, 12, 27),
    );
    await c.load(pull: pull);
    return c;
  }
}
