import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/pull_run_report.dart';
import 'package:school_app_flutter/features/schedule/data/teacher/teacher_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_cell.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_row.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekly_timetable.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/bloc/teacher_week_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/offline/offline_full_test_db.dart';

/// Le professeur : 7e A (secondaire) le lundi et le mercredi, 5e P (primaire)
/// le mercredi.
const _slot = TimeSlot(
  id: 's1',
  order: 1,
  startTime: '07:30:00',
  endTime: '08:20:00',
);
const _slot2 = TimeSlot(
  id: 's2',
  order: 2,
  startTime: '08:20:00',
  endTime: '09:10:00',
);

TimetableCell _cell(String id, String classroom) => TimetableCell(
  sessionId: id,
  coursId: 'k-$classroom',
  classroomId: classroom,
  classroomLabel: classroom,
  teacherId: 't1',
  teacherLabel: 'Prof',
  subjectLabel: 'Mathématiques',
);

final _mine = WeeklyTimetable(
  academicYearId: 'y',
  days: const [Weekday.mon, Weekday.wed],
  rows: [
    TimetableRow(
      timeSlot: _slot,
      cells: {Weekday.mon: _cell('a', 'c7'), Weekday.wed: _cell('b', 'c7')},
    ),
    TimetableRow(timeSlot: _slot2, cells: {Weekday.wed: _cell('c', 'p5')}),
  ],
);
const _none = WeeklyTimetable(academicYearId: 'y', days: [], rows: []);

void main() {
  late Database db;
  late StreamController<Set<String>> pulls;
  var today = DateTime.utc(2026, 6, 10); // mercredi
  Either<Failure, WeeklyTimetable> mine = Right(_mine);
  PullRunReport? report;

  setUp(() async {
    db = await openFullOfflineDb();
    pulls = StreamController.broadcast();
    today = DateTime.utc(2026, 6, 10);
    mine = Right(_mine);
    report = null;
    await db.insert('ref_academic_years', {
      'id': 'y',
      'name': '2025-2026',
      'is_current': 1,
    });
    for (final (id, code, order) in [('gp', 'PRI', 1), ('gs', 'SEC', 2)]) {
      await db.insert('ref_school_level_groups', {
        'id': id,
        'name': code,
        'code': code,
        'academic_year_id': 'y',
        'display_order': order,
      });
      await db.insert('ref_school_levels', {
        'id': 'l$id',
        'name': code,
        'code': 'L$code',
        'level_group_id': id,
      });
    }
    for (final (id, name, group, count) in [
      ('c7', '7e A', 'gs', 18),
      ('p5', '5e P', 'gp', 31),
      ('c8', '8e A', 'gs', 20),
    ]) {
      await db.insert('ref_classrooms', {
        'id': id,
        'academic_year_id': 'y',
        'school_level_group_id': group,
        'school_level_id': 'l$group',
        'name': name,
        'room': 'Salle $id',
        'total_count': count,
      });
    }
    // Un cours sans séance : sa classe garde son rang de couleur.
    await db.insert('ref_cours', {
      'id': 'k8',
      'owner_uid': 'u1',
      'classroom_id': 'c8',
      'ligne_bareme_id': 'b',
      'synced_at': 1,
    });
    await db.insert('school_calendars', {
      'id': 'cal',
      'school_id': 's',
      'year_label': '2025-2026',
      'status': 'PUBLISHED',
      'start_date': '2025-09-01',
      'end_date': '2026-07-03',
      'framework': 'INTEGRATED',
      'synced_at': 1,
    });
  });
  tearDown(() async {
    await pulls.close();
    await db.close();
  });

  Future<void> event(
    String nature,
    String start,
    String end, {
    String scope = 'SCHOOL',
  }) => db.insert('school_calendar_events', {
    'id': '$nature$start',
    'school_id': 's',
    'calendar_id': 'cal',
    'nature': nature,
    'title': nature,
    'start_date': start,
    'end_date': end,
    'scope': scope,
    'client_updated_at': 1,
    'synced_at': 1,
  });

  Future<void> published(String id, String teacher, String day, String slot) =>
      db.insert('tt_cells', {
        'id': id,
        'classroom_id': 'c8',
        'classroom_label': '8e A',
        'status': id.startsWith('d') ? 'DRAFT' : 'PUBLISHED',
        'day': day,
        'slot_id': slot,
        'start_minute': 450,
        'end_minute': 500,
        'cours_id': 'k8',
        'teacher_id': teacher,
        'teacher_label': 'Kashala Ngalula',
        'subject_label': 'Physique',
        'synced_at': 1,
      });

  TeacherWeekCubit build() {
    final cubit = TeacherWeekCubit(
      mine: (_) async => mine,
      reader: TeacherTimetableReader(
        db,
        calendar: ClassCalendarReader(db, schoolId: () => 's'),
        uid: () => 'u1',
      ),
      pull: ({required direction}) async => report,
      schoolToday: () => today,
      pulls: pulls.stream,
      watched: const {'schedule_sessions'},
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test('la semaine en cours, ses six jours datés, et les classes du '
      'professeur dans un ordre stable', () async {
    final cubit = build();
    await cubit.start('y', direction: false);
    final state = cubit.state;
    expect(state.status, TeacherWeekStatus.ready);
    expect(state.monday, DateTime.utc(2026, 6, 8));
    expect(state.todayWeekday, Weekday.wed);
    expect(state.selectedDay, Weekday.wed);
    expect(state.shown!.timetable.days, Weekday.values);
    // Primaire d'abord ; 8e A n'a pas de séance mais garde son rang.
    expect(state.classes.map((c) => c.id), ['p5', 'c7', 'c8']);
    expect(state.classes.first.students, 31);
  });

  test('un jour férié ferme le jour ; ses séances ne comptent plus', () async {
    await event('PUBLIC_HOLIDAY', '2026-06-08', '2026-06-08');
    final cubit = build();
    await cubit.start('y', direction: false);
    final week = cubit.state.shown!;
    expect(week.isClosed(Weekday.mon), isTrue);
    expect(week.isClosed(Weekday.wed), isFalse);
    expect(week.suspendedSessions, {'a'});
    expect(week.held.rows.expand((r) => r.cells.values).nonNulls, hasLength(2));
    expect(week.nextLessonDay(Weekday.mon), DateTime.utc(2026, 6, 10));
  });

  test('un congé du primaire ne suspend pas le secondaire', () async {
    await event('BREAK', '2026-06-10', '2026-06-10', scope: 'CYCLE:PRI');
    final cubit = build();
    await cubit.start('y', direction: false);
    final week = cubit.state.shown!;
    expect(week.suspendedSessions, {'c'});
    expect(week.isClosed(Weekday.wed), isFalse);
  });

  test(
    'changer de semaine relit le calendrier, revenir efface le choix',
    () async {
      await event('PUBLIC_HOLIDAY', '2026-06-15', '2026-06-15');
      final cubit = build();
      await cubit.start('y', direction: false);
      await cubit.shiftWeek(1);
      expect(cubit.state.monday, DateTime.utc(2026, 6, 15));
      expect(cubit.state.todayWeekday, isNull);
      expect(cubit.state.shown!.isClosed(Weekday.mon), isTrue);
      // Le lundi est fermé : la journée s'ouvre sur le premier jour de cours.
      expect(cubit.state.selectedDay, Weekday.wed);
      await cubit.goToday();
      expect(cubit.state.week, isNull);
      expect(cubit.state.isThisWeek, isTrue);
    },
  );

  test(
    'en août, rien n’est « aujourd’hui en classe » : tout est hors année',
    () async {
      today = DateTime.utc(2026, 8, 12);
      final cubit = build();
      await cubit.start('y', direction: false);
      expect(Weekday.values.every(cubit.state.shown!.isOutOfYear), isTrue);
      expect(cubit.state.shown!.suspendedSessions, {'a', 'b', 'c'});
    },
  );

  test('hors ligne et sans rien en local : la panne ; avec du local : la '
      'semaine gardée', () async {
    report = const PullRunReport.offline();
    mine = const Right(_none);
    final empty = build();
    await empty.start('y', direction: false);
    expect(empty.state.status, TeacherWeekStatus.failure);
    expect(empty.state.failure, isA<NetworkFailure>());

    mine = Right(_mine);
    await empty.reload();
    expect(empty.state.status, TeacherWeekStatus.ready);
  });

  test(
    'une descente relit sans squelette ; un échec garde la semaine',
    () async {
      final cubit = build();
      await cubit.start('y', direction: false);
      final seen = <TeacherWeekStatus>{};
      cubit.stream.listen((s) => seen.add(s.status));
      mine = const Left(StorageFailure());
      pulls.add({'schedule_sessions'});
      await pumpEventQueue();
      expect(cubit.state.status, TeacherWeekStatus.ready);
      expect(seen, isNot(contains(TeacherWeekStatus.loading)));
    },
  );

  group('la vue professeur', () {
    setUp(() async {
      await db.insert('ref_time_slots', {
        'id': 's1',
        'slot_order': 1,
        'start_time': '07:30:00',
        'end_time': '08:20:00',
        'synced_at': 1,
      });
      await published('p1', 't2', 'TUE', 's1');
      await published('d1', 't2', 'FRI', 's1');
    });

    test(
      'la direction lit les séances publiées, jamais un brouillon',
      () async {
        final cubit = build();
        await cubit.start('y', direction: true);
        expect(cubit.state.teachers.single.name, 'Kashala Ngalula');
        expect(cubit.state.teachers.single.subjects, ['Physique']);
        await cubit.selectTeacher('t2');
        final week = cubit.state.shown!;
        expect(week.sessionsOn(Weekday.tue).single.classroomLabel, '8e A');
        expect(week.sessionsOn(Weekday.fri), isEmpty);
        expect(cubit.state.classes.map((c) => c.id), ['c8']);
      },
    );

    test('un enseignant n’en a pas, même avec l’adresse d’un autre', () async {
      final cubit = build();
      unawaited(cubit.selectTeacher('t2'));
      await cubit.start('y', direction: false);
      expect(cubit.state.teachers, isEmpty);
      expect(cubit.state.teacher, isNull);
      expect(cubit.state.shown!.sessionsOn(Weekday.mon), hasLength(1));
    });
  });
}
