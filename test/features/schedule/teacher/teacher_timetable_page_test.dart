import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_seance_key.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/widgets/teacher_timetable_board.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_cell.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_row.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekly_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/teacher/teacher_class.dart';
import 'package:school_app_flutter/features/schedule/presentation/pages/teacher_timetable_page.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/bloc/teacher_week_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_day_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_session_chip.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_view_mode.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_week_grid.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/days_between.dart';

import '../../../helpers/capture_bench.dart';
import '../presentation/timetable/support/timetable_bench.dart'
    show loadMonospace;

class _Week extends MockCubit<TeacherWeekState> implements TeacherWeekCubit {}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Year extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

/// La maquette : Mme Kashala Ngalula, mercredi 10 juin 2026.
const _names = {'7a': '7e CTEB A', '7b': '7e CTEB B', '8a': '8e CTEB A'};
const _starts = ['07:30', '08:20', '09:10', '10:00', '10:20', '11:10', '12:00'];
const _ends = ['08:20', '09:10', '10:00', '10:20', '11:10', '12:00', '12:50'];

/// Créneau → jour → classe, comme sur la maquette.
const _plan = <int, Map<Weekday, String>>{
  0: {
    Weekday.mon: '7a',
    Weekday.tue: '7b',
    Weekday.thu: '8a',
    Weekday.fri: '7b',
    Weekday.sat: '7a',
  },
  1: {
    Weekday.mon: '7a',
    Weekday.tue: '7b',
    Weekday.thu: '8a',
    Weekday.fri: '8a',
    Weekday.sat: '7b',
  },
  2: {Weekday.wed: '7a', Weekday.fri: '7b'},
  4: {
    Weekday.mon: '8a',
    Weekday.wed: '7b',
    Weekday.thu: '8a',
    Weekday.fri: '7a',
  },
  5: {Weekday.tue: '8a', Weekday.thu: '7a'},
};

final _timetable = WeeklyTimetable(
  academicYearId: 'y',
  days: Weekday.values,
  rows: [
    for (var i = 0; i < _starts.length; i++)
      TimetableRow(
        timeSlot: TimeSlot(
          id: 's$i',
          order: i,
          startTime: _starts[i],
          endTime: _ends[i],
          label: i == 3 ? 'Récréation' : null,
          isBreak: i == 3,
        ),
        cells: {
          for (final MapEntry(:key, :value) in (_plan[i] ?? const {}).entries)
            key: TimetableCell(
              sessionId: '$i-${key.name}',
              coursId: 'k$value',
              classroomId: value,
              classroomLabel: _names[value]!,
              teacherId: 't',
              teacherLabel: 'Mme Kashala Ngalula',
              subjectLabel: 'Mathématiques',
              room: 'Salle ${value == '7a' ? 12 : 14}',
            ),
        },
      ),
  ],
);

final _ready = TeacherWeekState(
  today: DateTime.utc(2026, 6, 10),
  status: TeacherWeekStatus.ready,
  timetable: _timetable,
  classes: [
    for (final MapEntry(:key, :value) in _names.entries)
      TeacherClass(
        students: 18,
        option: TimetableClassOption(
          classroomId: key,
          name: value,
          cycleCode: 'SEC',
          cycleName: 'Secondaire',
          levelCode: '7',
          levelName: '7e',
        ),
      ),
  ],
);

/// Lundi férié pour tous, examens de la 8e A le jeudi.
TeacherWeekState _withCalendar() {
  CalendarElement element(CalendarNature nature, String title, DateTime day) =>
      CalendarElement(
        id: title,
        source: CalendarSource.school,
        nature: nature,
        title: title,
        startDate: day,
        endDate: day,
      );
  final monday = DateTime.utc(2026, 6, 8);
  final thursday = DateTime.utc(2026, 6, 11);
  final holiday = element(
    CalendarNature.publicHoliday,
    'Journée nationale',
    monday,
  );
  final exam = element(CalendarNature.exam, 'Examens de juin', thursday);
  return _ready.copyWith(
    calendars: {
      for (final id in _names.keys)
        id: ClassCalendarWeek(
          days: [
            CalendarDay(
              date: monday,
              elements: [holiday],
              topNature: holiday.nature,
            ),
            CalendarDay(
              date: thursday,
              elements: [if (id == '8a') exam],
              topNature: id == '8a' ? exam.nature : null,
            ),
          ],
        ),
    },
  );
}

const _teachers = [
  TimetableTeacher(
    id: 't2',
    name: 'Kashala Ngalula Marie-Joséphine',
    subjects: ['Mathématiques', 'Physique'],
  ),
];

void main() {
  late _Week cubit;

  Widget page(
    TeacherWeekState state, {
    List<String> permissions = const ['schedule.read', 'academics.course.read'],
  }) {
    cubit = _Week();
    when(() => cubit.state).thenReturn(state);
    when(
      () => cubit.start(any(), direction: any(named: 'direction')),
    ).thenAnswer((_) async {});
    when(cubit.followDay).thenAnswer((_) async {});
    when(cubit.goToday).thenAnswer((_) async {});
    when(() => cubit.shiftWeek(any())).thenAnswer((_) async {});
    when(() => cubit.openDay(any())).thenAnswer((_) async {});
    when(() => cubit.selectTeacher(any())).thenAnswer((_) async {});
    final auth = _Auth();
    when(() => auth.state).thenReturn(
      AuthState(status: AuthStatus.authenticated, permissions: permissions),
    );
    final year = _Year();
    when(() => year.state).thenReturn(
      const AcademicYearContextState(
        status: AcademicYearContextLoadStatus.success,
        context: AcademicYearContext(
          academicYear: AcademicYear(id: 'y', name: '2025-2026', current: true),
          schoolLevelGroups: [],
        ),
      ),
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<AcademicYearContextBloc>.value(value: year),
        BlocProvider<TeacherWeekCubit>.value(value: cubit),
      ],
      // 10:30 à Kinshasa.
      child: TeacherTimetablePage(
        clock: () => DateTime.utc(2026, 6, 10, 9, 30),
      ),
    );
  }

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  for (final (name, size, scale) in [
    ('tel', const Size(360, 740), 1.0),
    ('tel13', const Size(360, 740), 1.3),
    ('paysage', const Size(740, 360), 1.0),
    ('t7', const Size(600, 960), 1.0),
    ('t10', const Size(800, 1280), 1.0),
    ('t10l', const Size(1280, 800), 1.0),
    ('poste', const Size(1440, 900), 1.0),
    ('poste13', const Size(1440, 900), 1.3),
    ('grand', const Size(1920, 1080), 1.0),
  ]) {
    testWidgets('tient en $name', (tester) async {
      await tester.runAsync(loadMonospace);
      final direction = _withCalendar().copyWith(
        teachers: _teachers,
        teacherId: 't2',
      );
      for (final (kind, state) in [
        ('', _ready),
        ('_calendrier', direction),
        ('_jour', _ready.copyWith(mode: ScheduleViewMode.day)),
        ('_semaine', _ready.copyWith(mode: ScheduleViewMode.week)),
      ]) {
        await CaptureBench.pump(
          tester,
          page(state),
          size: size,
          textScale: scale,
        );
        expect(tester.takeException(), isNull, reason: '$name$kind');
        await CaptureBench.shoot(tester, 'edt_$name$kind');
        await close(tester);
      }
    });
  }

  testWidgets('toucher une séance ouvre son journal, à sa date', (
    tester,
  ) async {
    page(_ready);
    final opened = <JournalSeanceKey>[];
    await CaptureBench.pump(
      tester,
      Material(
        child: SingleChildScrollView(
          child: TeacherTimetableBoard(
            state: _ready,
            cubit: cubit,
            mode: ScheduleViewMode.week,
            clock: () => DateTime.utc(2026, 6, 10, 9, 30),
            onOpenSeance: opened.add,
          ),
        ),
      ),
      size: const Size(1440, 900),
    );
    // Mercredi, troisième heure : la seule 7e A de cette ligne.
    await tester.tap(find.text('7e CTEB A').at(2));
    expect(opened, hasLength(1));
    final seance = opened.single;
    expect(seance.coursId, 'k7a');
    final day = Weekday.values[seance.date.weekday - 1];
    final slot = int.parse(seance.timeSlotId.substring(1));
    expect(_plan[slot]![day], '7a');
    await close(tester);
  });

  testWidgets('la journée au téléphone, la semaine au-delà', (tester) async {
    await CaptureBench.pump(tester, page(_ready), size: const Size(360, 740));
    expect(find.byType(ScheduleDayView), findsOneWidget);
    await close(tester);
    await CaptureBench.pump(tester, page(_ready), size: const Size(800, 1280));
    expect(find.byType(ScheduleWeekGrid), findsOneWidget);
    expect(find.text('10 juin · auj.'), findsOneWidget);
    expect(find.text('Semaine du 8 au 13 juin 2026'), findsOneWidget);
    expect(find.text('18 séances · 15 h de cours'), findsOneWidget);
    await close(tester);
  });

  testWidgets('sans accès au journal, la semaine reste, sans porte', (
    tester,
  ) async {
    await CaptureBench.pump(
      tester,
      page(_ready, permissions: const ['schedule.read']),
    );
    expect(find.byType(ScheduleSessionChip), findsNWidgets(18));
    expect(
      tester
          .widgetList<ScheduleSessionChip>(find.byType(ScheduleSessionChip))
          .every((c) => c.onTap == null),
      isTrue,
    );
    await close(tester);
    await CaptureBench.pump(tester, page(_ready));
    expect(
      tester
          .widgetList<ScheduleSessionChip>(find.byType(ScheduleSessionChip))
          .every((c) => c.onTap != null),
      isTrue,
    );
    await close(tester);
  });

  testWidgets('la direction se reconnaît à `teacher.read`', (tester) async {
    await CaptureBench.pump(
      tester,
      page(_ready, permissions: const ['schedule.read', 'teacher.read']),
    );
    verify(() => cubit.start('y', direction: true)).called(1);
    await close(tester);
  });

  testWidgets('un jour sans cours propose le suivant', (tester) async {
    final monday = _withCalendar().copyWith(
      mode: ScheduleViewMode.day,
      timetable: WeeklyTimetable(
        academicYearId: 'y',
        days: Weekday.values,
        rows: [_timetable.rows[2]],
      ),
      day: Weekday.tue,
    );
    await CaptureBench.pump(tester, page(monday), size: const Size(360, 740));
    expect(find.text('Aucun cours ce jour'), findsOneWidget);
    await tester.ensureVisible(find.text('Voir le mercredi 10 juin'));
    await tester.tap(find.text('Voir le mercredi 10 juin'));
    verify(() => cubit.openDay(DateTime.utc(2026, 6, 10))).called(1);
    await close(tester);
  });

  for (final (name, state) in [
    ('chargement', TeacherWeekState(today: DateTime.utc(2026, 6, 10))),
    (
      'vide',
      _ready.copyWith(
        timetable: const WeeklyTimetable(
          academicYearId: 'y',
          days: Weekday.values,
          rows: [],
        ),
      ),
    ),
    (
      'reseau',
      _ready.copyWith(
        status: TeacherWeekStatus.failure,
        failure: const NetworkFailure(),
      ),
    ),
    (
      'refus',
      _ready.copyWith(
        status: TeacherWeekStatus.failure,
        failure: const UnauthorizedFailure(),
      ),
    ),
  ]) {
    testWidgets('état $name', (tester) async {
      await CaptureBench.pump(tester, page(state), size: const Size(360, 740));
      expect(tester.takeException(), isNull);
      if (name == 'refus') expect(find.text('Réessayer'), findsNothing);
      await CaptureBench.shoot(tester, 'edt_etat_$name');
      await close(tester);
    });
  }
}
