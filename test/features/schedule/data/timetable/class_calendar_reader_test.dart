import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../core/offline/offline_full_test_db.dart';

void main() {
  late Database db;
  late ClassCalendarReader reader;
  const classroom = TimetableClassOption(
    classroomId: 'c7a',
    name: '7e A',
    cycleCode: 'SEC',
    cycleName: 'Sec',
    levelCode: 'L7',
    levelName: '7e',
  );

  setUp(() async {
    db = await openFullOfflineDb();
    reader = ClassCalendarReader(db, schoolId: () => 's');
  });
  tearDown(() => db.close());

  Future<void> year(
    String label,
    String start,
    String end, {
    String status = 'PUBLISHED',
  }) => db.insert('school_calendars', {
    'id': label,
    'school_id': 's',
    'year_label': label,
    'status': status,
    'start_date': start,
    'end_date': end,
    'framework': 'INTEGRATED',
    'synced_at': 1,
  });

  Future<void> event(
    String calendar,
    String nature,
    String start,
    String end,
  ) => db.insert('school_calendar_events', {
    'id': '$calendar$start',
    'school_id': 's',
    'calendar_id': calendar,
    'nature': nature,
    'title': nature,
    'start_date': start,
    'end_date': end,
    'scope': 'SCHOOL',
    'client_updated_at': 1,
    'synced_at': 1,
  });

  Future<LessonsReturn?> resumption(DateTime today) =>
      reader.resumption(classroom, today: today, lessonDays: {Weekday.mon});

  group('la reprise', () {
    test('après les examens, dans l’année en cours', () async {
      await year('2026-2027', '2026-09-07', '2027-07-02');
      await event('2026-2027', 'EXAM', '2026-12-21', '2027-01-08');
      final back = await resumption(DateTime(2026, 12, 27));
      expect(back?.week, DateTime.utc(2027, 1, 11));
      expect(back?.nextDay, DateTime.utc(2027, 1, 11));
    });

    test('examens jusqu’au dernier jour : elle est à la rentrée suivante, si '
        'son calendrier est publié', () async {
      await year('2025-2026', '2025-09-01', '2026-07-03');
      await event('2025-2026', 'EXAM', '2026-06-15', '2026-07-03');
      expect(await resumption(DateTime(2026, 6, 23)), isNull);

      await year('2026-2027', '2026-09-07', '2027-07-02', status: 'DRAFT');
      expect(await resumption(DateTime(2026, 6, 23)), isNull);

      await db.update('school_calendars', {'status': 'PUBLISHED'});
      final back = await resumption(DateTime(2026, 6, 23));
      expect(back?.week, DateTime.utc(2026, 9, 7));
      expect(back?.nextDay, DateTime.utc(2026, 9, 7));
    });

    test('dernière semaine de cours : elle s’ouvre, et le prochain cours est à '
        'la rentrée', () async {
      await year('2025-2026', '2025-09-01', '2026-07-03');
      await year('2026-2027', '2026-09-07', '2027-07-02');
      final back = await resumption(DateTime(2026, 6, 30));
      expect(back?.week, DateTime.utc(2026, 6, 29));
      expect(back?.nextDay, DateTime.utc(2026, 9, 7));
    });
  });

  test('hors de l’année : l’été et les jours d’avant la rentrée ; jamais sans '
      'aucun calendrier publié', () async {
    Future<ClassCalendarWeek> week(DateTime monday) =>
        reader.week(classroom, monday, monday.add(const Duration(days: 6)));
    final august = DateTime.utc(2026, 8, 10);
    expect((await week(august)).isOutOfYear(august), isFalse);

    // La rentrée est un mercredi.
    await year('2026-2027', '2026-09-09', '2027-07-02');
    expect((await week(august)).isOutOfYear(august), isTrue);
    final first = await week(DateTime.utc(2026, 9, 7));
    expect(first.isOutOfYear(DateTime.utc(2026, 9, 7, 8)), isTrue);
    expect(first.isOutOfYear(DateTime.utc(2026, 9, 9, 8)), isFalse);
  });
}
