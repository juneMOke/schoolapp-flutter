import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Right;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/repositories/teacher_journals_repository.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/pages/teacher_journals_page.dart';

import '../../helpers/capture_bench.dart';

class _Repository extends Mock implements TeacherJournalsRepository {}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

final _monday = DateTime(2026, 6, 8);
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

final _week = TeacherJournalsWeek(
  today: DateTime(2026, 6, 10),
  monday: _monday,
  teacherCount: 4,
  toRemind: 2,
  toSign: 2,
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

void main() {
  late TeacherJournalsCubit cubit;
  late _Repository repository;

  setUpAll(() => CaptureBench.realFonts = true);

  Future<void> show(
    WidgetTester tester,
    TeacherJournalsState state, {
    Size size = const Size(1280, 1400),
    double scale = 1,
    TeacherJournalsWeek? answer,
  }) async {
    repository = _Repository();
    when(
      () => repository.week(monday: any(named: 'monday')),
    ).thenAnswer((_) async => Right(answer ?? _week));
    cubit = _Seeded(repository, state);
    addTearDown(cubit.close);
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
        ],
        child: const TeacherJournalsPage(),
      ),
      size: size,
      textScale: scale,
    );
  }

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  final ready = TeacherJournalsState(load: JournalsLoad.ready, week: _week);
  final screens = {
    'tous': ready,
    'relancer': ready.copyWith(view: JournalsView.toRemind),
    'viser': ready.copyWith(view: JournalsView.toSign),
    'vide': ready.copyWith(
      week: () => TeacherJournalsWeek(today: _monday, monday: _monday),
    ),
    'charge': const TeacherJournalsState(),
    'panne': const TeacherJournalsState(
      load: JournalsLoad.failure,
      failure: NetworkFailure(),
    ),
  };

  for (final (name, size, scale) in const [
    ('tel', Size(360, 740), 1.0),
    ('tel13', Size(360, 740), 1.3),
    ('paysage', Size(740, 360), 1.0),
    ('t7', Size(600, 960), 1.0),
    ('t10', Size(800, 1280), 1.0),
    ('t10l', Size(1280, 800), 1.0),
    ('poste', Size(1440, 900), 1.0),
    ('poste13', Size(1440, 900), 1.3),
    ('grand', Size(1920, 1080), 1.0),
  ]) {
    testWidgets('tient en $name', (tester) async {
      for (final MapEntry(:key, :value) in screens.entries) {
        await show(tester, value, size: size, scale: scale);
        expect(tester.takeException(), isNull, reason: '$name $key');
        await CaptureBench.shoot(tester, 'tj_${name}_$key');
        if (key == 'tous') {
          await tap(tester, find.text('M. Mbuyi Kanku'));
          expect(tester.takeException(), isNull, reason: '$name aperçu');
          await CaptureBench.shoot(tester, 'tj_${name}_apercu');
        }
        await close(tester);
      }
    });
  }

  testWidgets('ceux à qui il manque le plus de séances viennent d\'abord', (
    tester,
  ) async {
    await show(tester, ready);
    double y(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(y('Kashala Ngalula'), lessThan(y('M. Mbuyi Kanku')));
    expect(y('M. Mbuyi Kanku'), lessThan(y('Mme Banza Mujinga')));
    expect(y('Mme Banza Mujinga'), lessThan(y('M. Ngoy Kasongo')));
    expect(find.text('12 sur 15 séances remplies'), findsOneWidget);
    expect(
      find.text('2 séances à remplir, relance envoyée le 9 juin'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        RegExp('Lundi 8 juin : Modifiée depuis le visa, 2 sur 2 séances'),
      ),
      findsOneWidget,
    );
    await close(tester);
  });

  testWidgets('chercher par matière, sans les accents', (tester) async {
    await show(tester, ready);
    await tester.enterText(find.byType(TextField), 'geographie');
    await tester.pumpAndSettle();
    expect(find.text('Kashala Ngalula'), findsOneWidget);
    expect(find.text('M. Mbuyi Kanku'), findsNothing);
    await tester.enterText(find.byType(TextField), 'chimie');
    await tester.pumpAndSettle();
    expect(find.textContaining('ne correspond'), findsOneWidget);
    await close(tester);
  });

  testWidgets('les tuiles : les séances manquantes, les journées à viser', (
    tester,
  ) async {
    await show(tester, ready);
    await tap(tester, find.bySemanticsLabel(RegExp('À relancer. 2')));
    expect(find.text('Mar 10:20, Anglais 8e A'), findsOneWidget);
    expect(find.text('Mme Banza Mujinga'), findsNothing);
    await tap(tester, find.bySemanticsLabel(RegExp('À viser. 2')));
    expect(find.text('Mme Banza Mujinga'), findsNWidgets(2));
    expect(find.text('Lundi 8 juin'), findsOneWidget);
    expect(find.text('Mardi 9 juin'), findsOneWidget);
    await close(tester);
  });

  testWidgets('l\'aperçu dit qui a visé, et passe au suivant', (tester) async {
    await show(tester, ready);
    await tap(tester, find.text('Kashala Ngalula'));
    expect(find.text('2 séances passées ne sont pas remplies'), findsOneWidget);
    expect(
      find.textContaining('visée par MOKE Junior le 9 juin'),
      findsOneWidget,
    );
    await tap(tester, find.byTooltip('Enseignant suivant'));
    expect(find.text('1 séance passée n’est pas remplie'), findsOneWidget);
    await tap(tester, find.text('Fermer'));
    expect(find.text('Fermer'), findsNothing);
    await close(tester);
  });

  testWidgets('la semaine d\'avant, puis retour à celle en cours', (
    tester,
  ) async {
    await show(tester, ready);
    expect(find.text('Cette semaine'), findsOneWidget);
    await tap(tester, find.byTooltip('Semaine précédente'));
    verify(() => repository.week(monday: DateTime(2026, 6))).called(1);
    expect(find.textContaining('du 1 au 6 juin'), findsOneWidget);
    await tap(tester, find.text('Cette semaine'));
    expect(find.textContaining('du 8 au 13 juin'), findsOneWidget);
    await close(tester);
  });
}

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
