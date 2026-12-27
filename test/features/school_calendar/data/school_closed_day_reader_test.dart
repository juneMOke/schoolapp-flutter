import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_reference_dao.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/school_closed_day_reader.dart';
import 'package:school_app_flutter/features/school_calendar/data/wire/calendar_wire.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/offline/offline_full_test_db.dart';

void main() {
  late Database db;
  setUp(() async => db = await openFullOfflineDb());
  tearDown(() => db.close());

  /// L'année et ses cycles, comme le référentiel les pose ensemble.
  Future<void> seedYear(
    Map<String, String?> rhythms, {
    String name = 'MONT_AMBA_2025-2026',
    String start = '2025-09-01',
    String end = '2026-07-03',
    String schoolId = 's',
  }) async {
    final id = '$schoolId-$name';
    await db.insert('ref_academic_years', {
      'id': id,
      'name': name,
      'start_date': start,
      'end_date': end,
      'is_current': 1,
      'school_id': schoolId,
      'synced_at': 1,
    });
    for (final MapEntry(key: code, value: rhythm) in rhythms.entries) {
      await db.insert('ref_school_level_groups', {
        'id': '$id-$code',
        'name': code,
        'code': code,
        'period_type': rhythm,
        'academic_year_id': id,
        'display_order': 1,
        'synced_at': 1,
      });
    }
  }

  Future<void> seed(
    CalendarStatus status, {
    String yearLabel = '2025-2026',
    DateTime? start,
    DateTime? end,
    List<CalendarElement>? items,
  }) async {
    final from = start ?? DateTime.utc(2025, 9, 1);
    final to = end ?? DateTime.utc(2026, 7, 3);
    final dao = CalendarReferenceDao(db);
    await dao.applyFrameworks(
      [
        Pulled(
          NationalFramework(
            id: 'fw',
            yearLabel: yearLabel,
            version: 1,
            startDate: from,
            endDate: to,
            items:
                items ??
                [
                  CalendarElement(
                    id: 'ind',
                    source: CalendarSource.national,
                    nature: CalendarNature.publicHoliday,
                    title: 'Indépendance',
                    startDate: DateTime.utc(2026, 6, 30),
                    endDate: DateTime.utc(2026, 6, 30),
                  ),
                  CalendarElement(
                    id: 'sec',
                    source: CalendarSource.national,
                    nature: CalendarNature.holidayBreak,
                    title: 'Congé du secondaire',
                    startDate: DateTime.utc(2026, 6, 1),
                    endDate: DateTime.utc(2026, 6, 5),
                    scope: const CycleScope('SEC'),
                  ),
                ],
          ),
          1,
        ),
      ],
      schoolId: 's',
      nowMs: 1,
    );
    await dao.applyCalendars(
      [
        Pulled(
          SchoolCalendar(
            id: 'cal',
            yearLabel: yearLabel,
            status: status,
            startDate: from,
            endDate: to,
            framework: FrameworkState.integrated,
            revision: 1,
          ),
          1,
        ),
      ],
      schoolId: 's',
      nowMs: 1,
    );
  }

  test(
    'E13 : un férié de toute l’école ferme la journée de l’enseignant',
    () async {
      await seed(CalendarStatus.published);
      final reader = SchoolClosedDayReader(db, schoolId: () => 's');
      expect(
        (await reader.closingOf(DateTime(2026, 6, 30))).map((e) => e.title),
        ['Indépendance'],
      );
      expect(await reader.closingOf(DateTime(2026, 6, 29)), isEmpty);
    },
  );

  test('un congé d’un seul cycle ne ferme pas la journée', () async {
    await seed(CalendarStatus.published);
    final reader = SchoolClosedDayReader(db, schoolId: () => 's');
    expect(await reader.closingOf(DateTime(2026, 6, 2)), isEmpty);
  });

  test('un brouillon de calendrier ne se voit pas ailleurs (R18)', () async {
    await seed(CalendarStatus.draft);
    final reader = SchoolClosedDayReader(db, schoolId: () => 's');
    expect(await reader.closingOf(DateTime(2026, 6, 30)), isEmpty);
  });

  test('année sans cycle : la portée « l’école » seule', () async {
    await seed(CalendarStatus.published);
    await seedYear(const {});
    final reader = SchoolClosedDayReader(db, schoolId: () => 's');
    expect(await reader.closedDays(), {'2026-06-30'});
  });

  test('un brouillon ne ferme aucun jour', () async {
    await seed(CalendarStatus.draft);
    await seedYear({'SEC': 'SEMESTER'});
    final reader = SchoolClosedDayReader(db, schoolId: () => 's');
    expect(await reader.closedDays(), isEmpty);
  });

  group('les cycles de l’année', () {
    test('le congé du seul cycle de l’école ferme le registre et '
        'Mon journal', () async {
      await seed(CalendarStatus.published);
      await seedYear({'SEC': 'SEMESTER'});
      final reader = SchoolClosedDayReader(db, schoolId: () => 's');
      expect(await reader.closedDays(), {
        '2026-06-01',
        '2026-06-02',
        '2026-06-03',
        '2026-06-04',
        '2026-06-05',
        '2026-06-30',
      });
      expect(
        (await reader.closingOf(DateTime(2026, 6, 2))).map((e) => e.title),
        ['Congé du secondaire'],
      );
    });

    test('un autre cycle a cours : le jour reste ouvert', () async {
      await seed(CalendarStatus.published);
      await seedYear({'SEC': 'SEMESTER', 'PRI': 'TRIMESTER'});
      final reader = SchoolClosedDayReader(db, schoolId: () => 's');
      expect(await reader.closedDays(), {'2026-06-30'});
      expect(await reader.closingOf(DateTime(2026, 6, 2)), isEmpty);
    });

    test('14 octobre : un congé par cycle ferme Mon journal ; '
        '21 octobre : le primaire seul, non', () async {
      CalendarElement leave(String code, int day, String title) =>
          CalendarElement(
            id: '$code-$day',
            source: CalendarSource.national,
            nature: CalendarNature.holidayBreak,
            title: title,
            startDate: DateTime.utc(2026, 10, day),
            endDate: DateTime.utc(2026, 10, day),
            scope: CycleScope(code),
          );
      await seed(
        CalendarStatus.published,
        yearLabel: '2026-2027',
        start: DateTime.utc(2026, 9),
        end: DateTime.utc(2027, 7, 2),
        items: [
          leave('PRI', 14, 'Fête du primaire'),
          leave('HUM', 14, 'Fête des humanités'),
          leave('PRI', 21, 'Congé du primaire'),
        ],
      );
      await seedYear(
        {'PRI': 'TRIMESTER', 'HUM': 'SEMESTER'},
        name: '2026-2027',
        start: '2026-09-01',
        end: '2027-07-02',
      );
      final reader = SchoolClosedDayReader(db, schoolId: () => 's');
      expect(
        (await reader.closingOf(DateTime(2026, 10, 14))).map((e) => e.title),
        unorderedEquals(['Fête du primaire', 'Fête des humanités']),
      );
      expect(await reader.closingOf(DateTime(2026, 10, 21)), isEmpty);
      expect(await reader.closedDays(), {'2026-10-14'});
    });

    test('ni l’année ni l’école voisines ne prêtent leurs cycles', () async {
      await seed(CalendarStatus.published);
      await seedYear(const {});
      await seedYear(
        {'SEC': 'SEMESTER'},
        name: '2024-2025',
        start: '2024-09-02',
        end: '2025-07-02',
      );
      await seedYear({'SEC': 'SEMESTER'}, schoolId: 'autre');
      final reader = SchoolClosedDayReader(db, schoolId: () => 's');
      expect(await reader.closedDays(), {'2026-06-30'});
    });

    test('un congé hors de l’année scolaire ne compte pas', () async {
      await seed(CalendarStatus.published);
      await seedYear({'SEC': 'SEMESTER'}, end: '2026-06-03');
      final reader = SchoolClosedDayReader(db, schoolId: () => 's');
      expect(await reader.closedDays(), {
        '2026-06-01',
        '2026-06-02',
        '2026-06-03',
      });
    });
  });
}
