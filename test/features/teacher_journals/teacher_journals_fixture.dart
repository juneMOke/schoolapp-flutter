import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Right;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_entry.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_status.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/repositories/teacher_journals_repository.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_sheet_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/pages/teacher_journals_page.dart';

import '../../helpers/capture_bench.dart';

class JournalsRepository extends Mock implements TeacherJournalsRepository {}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

final tjMonday = DateTime(2026, 6, 8);
final _visa = JournalGesture(by: 'MOKE Junior', at: DateTime.utc(2026, 6, 9));

/// Une lettre par jour : V visée, M modifiée depuis, C complète, I incomplète,
/// E en cours, A à venir, « - » sans cours.
List<TeacherJournalDay> _days(String states) => [
  for (final (i, s) in states.split('').indexed)
    TeacherJournalDay(
      date: DateTime(2026, 6, 8 + i),
      state: switch (s) {
        'V' || 'M' => JournalDayState.visaed,
        'C' => JournalDayState.complete,
        'I' => JournalDayState.incomplete,
        'E' => JournalDayState.today,
        'A' => JournalDayState.upcoming,
        _ => JournalDayState.none,
      },
      expected: s == '-' ? 0 : 2,
      filled: 'VMC'.contains(s) ? 2 : (s == 'I' ? 1 : 0),
      visa: 'VM'.contains(s) ? _visa : null,
      changedSinceVisa: s == 'M',
    ),
];

MissingSession _missing(int day, String start, String subject) =>
    MissingSession(
      courseId: 'c',
      date: DateTime(2026, 6, day),
      timeSlotId: 's$day',
      start: start,
      subject: subject,
      className: '8e A',
    );

final tjWeek = TeacherJournalsWeek(
  today: DateTime(2026, 6, 10),
  monday: tjMonday,
  teacherCount: 4,
  toRemind: 2,
  toSign: 2,
  unreadReplies: 1,
  filled: 12,
  due: 15,
  teachers: [
    TeacherJournal(
      teacherId: 't1',
      name: 'Banza Mujinga',
      sex: 'F',
      subjects: const ['Sciences'],
      courses: 2,
      filled: 4,
      due: 4,
      days: _days('CC-AA-'),
    ),
    TeacherJournal(
      teacherId: 't2',
      name: 'Mbuyi Kanku',
      sex: 'M',
      subjects: const ['Anglais'],
      courses: 2,
      lateCourses: 1,
      filled: 2,
      due: 3,
      days: _days('MI-AAA'),
      missing: [_missing(9, '10:20', 'Anglais')],
    ),
    TeacherJournal(
      teacherId: 't3',
      name: 'Kashala Ngalula',
      subjects: const ['Histoire', 'Géographie', 'Éducation civique'],
      courses: 3,
      lateCourses: 2,
      filled: 2,
      due: 4,
      days: _days('VIEAAA'),
      missing: [
        _missing(9, '11:10', 'Géographie'),
        _missing(9, '12:00', 'Histoire'),
      ],
      reminder: _visa,
      remindedToday: true,
    ),
    TeacherJournal(
      teacherId: 't4',
      name: 'Ngoy Kasongo',
      sex: 'M',
      subjects: const ['Religion'],
      days: _days('------'),
    ),
  ],
);

SheetLine _line(
  String subject,
  String slot,
  String start, {
  bool filled = false,
}) => SheetLine(
  line: JournalLine(
    timeSlotId: slot,
    slot: TimeSlot(
      id: slot,
      order: start.compareTo('10') > 0 ? 2 : 1,
      startTime: '$start:00',
      endTime: start == '11:10' ? '12:00:00' : '12:50:00',
    ),
    coursId: 'c',
    subjectLabel: subject,
    classroomLabel: '8e A',
    status: filled ? JournalStatus.filled : JournalStatus.missing,
    entry: filled
        ? JournalEntry(
            id: 'e',
            coursId: 'c',
            date: tjMonday,
            timeSlotId: slot,
            fields: const JournalFields(
              objectif: 'Être capable de comparer deux fractions',
              contenu: 'Comparer deux fractions',
              strategie: 'Travail en groupes, exposé',
              evaluation: 'Exercices 3 et 4',
            ),
          )
        : null,
  ),
  chapter: filled ? 'Les fractions' : null,
  lesson: filled ? 'Comparer' : null,
  rank: filled ? (rank: 2, count: 4, done: true) : null,
);

/// La fiche de l'enseignant `t3` : lundi visé, mardi à moitié rempli.
TeacherJournalSheet tjSheet({bool signed = true}) {
  final days = _days(signed ? 'VIEAA-' : 'CIEAA-');
  return TeacherJournalSheet(
    today: tjWeek.today,
    monday: tjMonday,
    teacher: tjWeek.teachers[2],
    courses: const [
      SheetCourse(
        courseId: 'c',
        subject: 'Histoire',
        className: '8e A',
        progress: ClassProgress(
          classroomId: 'k',
          seen: 20,
          expected: 45,
          late: true,
          started: true,
        ),
      ),
      SheetCourse(
        courseId: 'd',
        subject: 'Géographie',
        className: '7e B',
        progress: ClassProgress(classroomId: 'l'),
      ),
    ],
    days: [
      SheetDay(
        day: days[0],
        lines: [_line('Histoire', 's1', '12:00', filled: true)],
        remarks: [
          JournalRemark(
            id: 'r',
            date: tjMonday,
            courseId: 'c',
            timeSlotId: 's1',
            text: 'Notez les élèves à reprendre',
            by: 'MOKE Junior',
            at: DateTime.utc(2026, 6, 9),
            readAt: DateTime.utc(2026, 6, 9, 10),
            replies: [
              RemarkReply(
                id: 'p',
                text: 'C’est noté, je les reprends jeudi',
                at: DateTime.utc(2026, 6, 9, 12),
              ),
            ],
          ),
        ],
      ),
      SheetDay(
        day: days[1],
        lines: [
          _line('Géographie', 's2', '11:10'),
          _line('Histoire', 's3', '12:00', filled: true),
        ],
        remarks: [
          JournalRemark(
            id: 'j',
            date: days[1].date,
            text: 'Complétez la fin de matinée',
            at: DateTime.utc(2026, 6, 9),
          ),
        ],
      ),
      for (final d in days.skip(2)) SheetDay(day: d),
    ],
  );
}

final tjReply = UnreadReply(
  id: 'p',
  teacherId: 't3',
  name: 'Kashala Ngalula',
  sex: 'F',
  date: tjMonday,
  courseId: 'c',
  timeSlotId: 's1',
  subject: 'Histoire',
  className: '8e A',
  remark: 'Notez les élèves à reprendre',
  remarkBy: 'MOKE Junior',
  text: 'C’est noté, je les reprends jeudi',
  at: DateTime.utc(2026, 6, 9, 12),
);

const tjFormats = [
  ('tel', Size(360, 740), 1.0),
  ('tel13', Size(360, 740), 1.3),
  ('paysage', Size(740, 360), 1.0),
  ('t7', Size(600, 960), 1.0),
  ('t10', Size(800, 1280), 1.0),
  ('t10l', Size(1280, 800), 1.0),
  ('poste', Size(1440, 900), 1.0),
  ('poste13', Size(1440, 900), 1.3),
  ('grand', Size(1920, 1080), 1.0),
];

final tjReady = TeacherJournalsState(load: JournalsLoad.ready, week: tjWeek);

/// Un cubit qui part d'un état donné ; sa première lecture ne le change pas.
class _Seeded extends TeacherJournalsCubit {
  bool _opened = false;

  _Seeded(TeacherJournalsRepository repository, TeacherJournalsState state)
    : super(repository: repository, schoolToday: () => DateTime(2026, 6, 10)) {
    emit(state);
  }

  @override
  Future<void> load({bool quiet = false}) async {
    if (_opened) return super.load(quiet: quiet);
    _opened = true;
  }
}

/// La page sur un serveur simulé.
class TjBench {
  late JournalsRepository repository;
  late TeacherJournalsCubit cubit;

  static void setUp() {
    CaptureBench.realFonts = true;
    registerFallbackValue(DateTime(2026));
    registerFallbackValue((
      id: '',
      teacherId: '',
      date: DateTime(2026),
      courseId: null,
      timeSlotId: null,
      text: '',
    ));
  }

  Future<void> show(
    WidgetTester tester,
    TeacherJournalsState state, {
    Size size = const Size(1280, 1400),
    double scale = 1,
    TeacherJournalSheet? sheet,
  }) async {
    repository = JournalsRepository();
    when(
      () => repository.week(monday: any(named: 'monday')),
    ).thenAnswer((_) async => Right(tjWeek));
    when(
      () => repository.sheet(any(), monday: any(named: 'monday')),
    ).thenAnswer((_) async => Right(sheet ?? tjSheet()));
    when(() => repository.replies()).thenAnswer((_) async => Right([tjReply]));
    cubit = _Seeded(repository, state);
    final sheets = TeacherSheetCubit(repository);
    addTearDown(cubit.close);
    addTearDown(sheets.close);
    final auth = _Auth();
    when(() => auth.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        permissions: ['academics.journal.review'],
      ),
    );
    await CaptureBench.pump(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<TeacherJournalsCubit>.value(value: cubit),
          BlocProvider<TeacherSheetCubit>.value(value: sheets),
        ],
        child: const TeacherJournalsPage(),
      ),
      size: size,
      textScale: scale,
    );
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }
}
