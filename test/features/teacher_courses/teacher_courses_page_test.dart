import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Left, Right;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/school_programmes/data/school_programmes_wire.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/teacher_courses_cubit.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/pages/teacher_courses_page.dart';

import '../../helpers/capture_bench.dart';
import '../school_programmes/programmes_fixture.dart';

class _Courses extends MockCubit<TeacherCoursesState>
    implements TeacherCoursesCubit {}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const _draft = TeacherChapterDraft(
  id: 'c6',
  branchId: 'l1',
  title: 'Statistique',
  periodId: 'retirée',
  lessons: ['Lire un tableau', 'La moyenne'],
  goals: ['Calculer une moyenne'],
  strategies: ['Travail en groupe'],
);

TeacherCourse _course({
  Map<String, ChapterSync> unsent = const {},
  List<Map<String, Object?>>? chapters,
}) => TeacherCourse(
  programme: SchoolProgrammesWire.detail(detailJson(chapters: chapters)),
  yearId: 'y',
  readyLessons: const {'c4-1', 'c4-2', 'c4-3', 'c4-4', 'c3-1'},
  mine: const {'c6'},
  unsent: unsent,
  tones: const {'a': 0, 'b': 1, 'c': 2},
  next: {
    'a': (start: DateTime(2027, 1, 13, 11, 10), ongoing: false),
    'b': (start: DateTime(2027, 1, 12, 8), ongoing: true),
  },
);

void main() {
  late _Courses cubit;

  setUpAll(() {
    CaptureBench.realFonts = true;
    registerFallbackValue(_course());
    registerFallbackValue(_draft);
  });

  Widget page(TeacherCoursesState state, {bool writes = true}) {
    cubit = _Courses();
    var ids = 0;
    when(() => cubit.state).thenReturn(state);
    when(() => cubit.today).thenReturn(opToday);
    when(() => cubit.newId).thenReturn(() => 'neuf-${ids++}');
    when(cubit.load).thenAnswer((_) async {});
    when(cubit.refresh).thenAnswer((_) async {});
    when(() => cubit.show(any())).thenAnswer((_) async {});
    when(() => cubit.discard(any())).thenAnswer((_) async => null);
    when(
      () => cubit.draftOf(any(), any()),
    ).thenAnswer((_) async => const Right(_draft));
    when(
      () => cubit.saveChapter(any(), any()),
    ).thenAnswer((_) async => const Right((id: 'n1', resourcesKept: true)));
    final auth = _Auth();
    when(() => auth.state).thenReturn(
      AuthState(
        status: AuthStatus.authenticated,
        permissions: [
          'academics.course.read',
          if (writes) 'academics.programme.write',
        ],
      ),
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<TeacherCoursesCubit>.value(value: cubit),
      ],
      child: const TeacherCoursesPage(),
    );
  }

  TeacherCoursesState of(List<TeacherCourse> courses) => TeacherCoursesState(
    load: TeacherCoursesLoad.ready,
    data: TeacherCourses(courses: courses),
  );
  const ChapterSync refused = (
    state: RecordSyncState.failed,
    code: 'SOUS_PERIODE_MISMATCH',
  );
  const ChapterSync waiting = (state: RecordSyncState.pending, code: null);

  final ready = of([_course()]);
  final open = ready.copyWith(courseId: () => 'maths');
  final refusedOpen = of([
    _course(unsent: const {'c6': refused}),
  ]).copyWith(courseId: () => 'maths');

  final screens = {
    'liste': ready,
    'retard': ready.copyWith(view: TeacherCoursesView.late),
    'sanscours': of(const []),
    'attente': const TeacherCoursesState(
      load: TeacherCoursesLoad.ready,
      data: TeacherCourses(awaitingFirstPull: true),
    ),
    'cours': open,
    'branche': open.copyWith(branchId: () => 'l1'),
    'refuse': refusedOpen,
    'programmevide': of([
      _course(chapters: const []),
    ]).copyWith(courseId: () => 'maths'),
    'charge': const TeacherCoursesState(),
    'panne': const TeacherCoursesState(
      load: TeacherCoursesLoad.failure,
      failure: StorageFailure('x'),
    ),
  };

  const formats = [
    ('tel', Size(360, 740), 1.0),
    ('tel13', Size(360, 740), 1.3),
    ('paysage', Size(740, 360), 1.0),
    ('t7', Size(600, 960), 1.0),
    ('t7l', Size(960, 600), 1.0),
    ('t10', Size(800, 1280), 1.0),
    ('t10l', Size(1280, 800), 1.0),
    ('poste', Size(1440, 900), 1.0),
    ('poste13', Size(1440, 900), 1.3),
    ('grand', Size(1920, 1080), 1.0),
  ];

  Future<void> show(
    WidgetTester tester,
    TeacherCoursesState state, {
    Size size = const Size(1280, 1800),
    double scale = 1,
    bool writes = true,
  }) => CaptureBench.pump(
    tester,
    page(state, writes: writes),
    size: size,
    textScale: scale,
  );

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  for (final (name, size, scale) in formats) {
    testWidgets('tient en $name', (tester) async {
      for (final MapEntry(:key, :value) in screens.entries) {
        await show(tester, value, size: size, scale: scale);
        expect(tester.takeException(), isNull, reason: '$name $key');
        await CaptureBench.shoot(tester, 'mc_${name}_$key');
        await close(tester);
      }
    });

    testWidgets('les fenêtres tiennent en $name', (tester) async {
      final popins = {
        'cours': (ready, [find.byTooltip('Voir Mathématiques, 7e CTEB')]),
        'chapitre': (open, [find.byTooltip('Voir Fractions')]),
        'lecon': (
          open,
          [
            find.byTooltip('Voir Fractions'),
            find.byTooltip('Voir Leçon 3 de Fractions'),
          ],
        ),
        'refuse': (refusedOpen, [find.byTooltip('Voir Statistique')]),
        'nouveau': (open, [find.text('Ajouter un chapitre')]),
      };
      for (final MapEntry(:key, value: (state, steps)) in popins.entries) {
        await show(tester, state, size: size, scale: scale);
        for (final step in steps) {
          await tap(tester, step);
        }
        expect(tester.takeException(), isNull, reason: '$name $key');
        await CaptureBench.shoot(tester, 'mc_${name}_f_$key');
        await close(tester);
      }
    });
  }

  testWidgets('la liste dit où en est chaque classe', (tester) async {
    await show(tester, ready);
    expect(find.text('Fractions, leçon 2 sur 4'), findsOneWidget);
    expect(find.text('5 leçons prêtes sur 24'), findsOneWidget);
    await tap(tester, find.text('Ouvrir'));
    verify(() => cubit.openCourse('maths')).called(1);
    await tap(tester, find.text('En retard'));
    verify(() => cubit.showView(TeacherCoursesView.late)).called(1);
    await close(tester);
  });

  testWidgets('l\'aperçu annonce la prochaine séance', (tester) async {
    await show(tester, ready);
    await tap(tester, find.byTooltip('Voir Mathématiques, 7e CTEB'));
    expect(find.text('Prochaine séance demain à 11:10'), findsOneWidget);
    expect(find.text('Séance en ce moment'), findsOneWidget);
    await tap(tester, find.text('Ouvrir le cours'));
    verify(() => cubit.openCourse('maths')).called(1);
    await close(tester);
  });

  testWidgets('une sous-branche filtre sans renuméroter', (tester) async {
    final chapters = [
      chapterJson('c1', 1, 'Un', 'p1'),
      {...chapterJson('c2', 2, 'Deux', 'p2'), 'ligneBaremeId': 'l2'},
    ];
    await show(
      tester,
      of([
        _course(chapters: chapters),
      ]).copyWith(courseId: () => 'maths', branchId: () => 'l2'),
    );
    expect(find.byTooltip('Voir Un'), findsNothing);
    expect(find.byTooltip('Voir Deux'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    await tap(tester, find.text('Tout'));
    verify(() => cubit.showBranch(null)).called(1);
    await close(tester);
  });

  testWidgets('créer : le titre manque, puis le chapitre part', (tester) async {
    await show(tester, open);
    await tap(tester, find.text('Ajouter un chapitre'));
    await tap(tester, find.text('Créer le chapitre'));
    verifyNever(() => cubit.saveChapter(any(), any()));
    expect(find.text('Donnez un titre au chapitre.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Les aires');
    await tester.pump();
    await tap(tester, find.text('Choisir'));
    await tap(tester, find.text('Géométrie').hitTestable());
    await tap(tester, find.text('Créer le chapitre'));
    final sent =
        verify(() => cubit.saveChapter(any(), captureAny())).captured.single
            as TeacherChapterDraft;
    expect(sent.title, 'Les aires');
    expect(sent.branchId, 'l2');
    expect(sent.periodId, 'p2', reason: 'la période en cours');
    expect(sent.lessons, isEmpty);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    verify(() => cubit.show('n1')).called(1);
    expect(find.textContaining('Chapitre ajouté pour'), findsOneWidget);
    await close(tester);
  });

  testWidgets('un échec d\'enregistrement garde la saisie', (tester) async {
    await show(tester, refusedOpen);
    when(
      () => cubit.saveChapter(any(), any()),
    ).thenAnswer((_) async => const Left(StorageFailure('x')));
    await tap(tester, find.byTooltip('Voir Statistique'));
    expect(find.textContaining('Sa période n’existe plus'), findsOneWidget);
    await tap(tester, find.text('Corriger'));
    expect(find.text('Calculer une moyenne'), findsOneWidget);
    // La période retirée est à choisir de nouveau.
    await tap(tester, find.text('Enregistrer et renvoyer'));
    verifyNever(() => cubit.saveChapter(any(), any()));
    await tap(tester, find.text('3ème période').hitTestable());
    await tap(tester, find.text('Enregistrer et renvoyer'));
    final sent =
        verify(() => cubit.saveChapter(any(), captureAny())).captured.single
            as TeacherChapterDraft;
    expect(sent.id, 'c6');
    expect(sent.periodId, 'p3');
    expect(sent.lessons, _draft.lessons);
    expect(sent.goals, _draft.goals);
    expect(sent.strategies, _draft.strategies);
    expect(find.textContaining('n’a pas pu être enregistré'), findsOneWidget);
    await close(tester);
  });

  testWidgets('un chapitre refusé se retire après confirmation', (
    tester,
  ) async {
    await show(tester, refusedOpen);
    await tap(tester, find.byTooltip('Voir Statistique'));
    await tap(tester, find.text('Retirer'));
    expect(find.text('Retirer « Statistique » ?'), findsOneWidget);
    await tap(tester, find.text('Retirer').hitTestable());
    verify(() => cubit.discard('c6')).called(1);
    await close(tester);
  });

  testWidgets('un chapitre pas encore envoyé ne s\'ouvre pas', (tester) async {
    await show(
      tester,
      of([
        _course(unsent: const {'c6': waiting}),
      ]).copyWith(courseId: () => 'maths'),
    );
    await tap(tester, find.byTooltip('Voir Statistique'));
    expect(find.textContaining('attend le réseau'), findsOneWidget);
    await tap(tester, find.text('Ouvrir le chapitre'));
    expect(find.text('Ouvrir le chapitre'), findsOneWidget);
    expect(find.text('Corriger'), findsNothing);
    await close(tester);
  });

  testWidgets('retour : de la leçon au chapitre, sans fermer', (tester) async {
    await show(tester, open);
    await tap(tester, find.byTooltip('Voir Fractions'));
    await tap(tester, find.byTooltip('Voir Leçon 3 de Fractions'));
    expect(find.text('Non traitée : manque de temps'), findsWidgets);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Ouvrir le chapitre'), findsOneWidget);
    expect(find.byTooltip('Voir Leçon 3 de Fractions'), findsOneWidget);
    await close(tester);
  });

  testWidgets('sans le droit d\'écrire, rien ne s\'ajoute', (tester) async {
    await show(tester, refusedOpen, writes: false);
    expect(find.text('Ajouter un chapitre'), findsNothing);
    await tap(tester, find.byTooltip('Voir Statistique'));
    expect(find.text('Corriger'), findsNothing);
    expect(find.text('Retirer'), findsNothing);
    await close(tester);
  });
}
