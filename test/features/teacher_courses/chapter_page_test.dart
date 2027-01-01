import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Left, Right, unit;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_enums.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_note.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_ressource.dart';
import 'package:school_app_flutter/features/course_programme/domain/repositories/chapitre_children_repository.dart';
import 'package:school_app_flutter/features/school_programmes/data/school_programmes_wire.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/repositories/teacher_courses_repository.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/chapter_cubit.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/teacher_courses_cubit.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/pages/chapter_page.dart';

import '../../helpers/capture_bench.dart';
import '../school_programmes/programmes_fixture.dart';

class _Repository extends Mock implements TeacherCoursesRepository {}

class _Children extends Mock implements ChapitreChildrenRepository {}

class _Signals extends Mock implements ResourceSyncSignals {}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const _blocks = [
  LessonBlock(id: 't1', type: LessonBlockType.title, text: 'Situation'),
  LessonBlock(
    id: 's1',
    type: LessonBlockType.situation,
    text: 'Grâce fait [[1/2]] du trajet en bus et [[1/3]] à moto.',
  ),
  LessonBlock(id: 't2', type: LessonBlockType.title, text: 'À savoir'),
  LessonBlock(
    id: 'l1',
    type: LessonBlockType.list,
    items: [
      'Même dénominateur : on additionne les numérateurs',
      'Sinon, on réduit d’abord au même dénominateur',
      'On simplifie',
    ],
  ),
  LessonBlock(
    id: 'p1',
    type: LessonBlockType.paragraph,
    text: 'Pour Grâce : [[1/2]] + [[1/3]] = [[5/6]].',
  ),
  LessonBlock(
    id: 'k1',
    type: LessonBlockType.keyPoint,
    text: 'On n’additionne jamais les dénominateurs.',
  ),
  LessonBlock(
    id: 'x1',
    type: LessonBlockType.example,
    text: 'Calculer [[5/6]] − [[1/4]].',
  ),
  LessonBlock(id: 't3', type: LessonBlockType.title, text: 'Exercices'),
  LessonBlock(
    id: 'e1',
    type: LessonBlockType.exercise,
    text: 'Calculez [[2/7]] + [[3/7]].',
    answer: 'Cinq septièmes',
  ),
  LessonBlock(
    id: 'e2',
    type: LessonBlockType.exercise,
    text: 'Calculez [[3/4]] + [[2/5]].',
  ),
];

final _sheet = ChapterSheet(
  goals: const [
    ChapterGoal(
      id: 'g1',
      text: 'Appliquer la méthode vue en classe',
      reachedIn: {'a', 'b'},
    ),
    ChapterGoal(
      id: 'g2',
      text: 'Résoudre un problème en autonomie',
      reachedIn: {'b'},
    ),
  ],
  strategies: const ['Travail en groupe', 'Jeu de rôle'],
  notes: [
    ChapitreNote(
      id: 'n1',
      chapitreId: 'x',
      texte: 'Revoir la réduction avec trois élèves.',
      ecriteLe: DateTime.utc(2027, 1, 11, 9),
    ),
  ],
  resources: const [
    ChapitreRessource(
      id: 'r1',
      chapitreId: 'x',
      type: RessourceType.lien,
      nom: 'Vidéo sur les fractions',
      url: 'https://example.org',
    ),
  ],
  contents: const {'c3-2': _blocks},
  evaluations: [
    ChapterEvaluation(
      id: 'ev1',
      coursId: 'ka',
      classroomId: 'a',
      type: TypeEvaluation.interro,
      title: 'Interrogation 2 : fractions',
      date: DateTime.utc(2027, 1, 8),
    ),
  ],
);

OpenChapter _open({
  String chapter = 'c3',
  ChapterSheet? sheet,
  int lessons = 4,
}) {
  final programme = SchoolProgrammesWire.detail(
    detailJson(
      chapters: [
        chapterJson('c1', 1, 'Nombres naturels', 'p1'),
        chapterJson(
          'c3',
          3,
          'Fractions',
          'p2',
          started: ['a', 'b'],
          state: 'EN_COURS',
        ),
        chapterJson(
          'c6',
          6,
          'Statistique',
          'p3',
          teacher: true,
          lessons: lessons,
        ),
      ],
    ),
  );
  return OpenChapter(
    course: TeacherCourse(
      programme: programme,
      yearId: 'y',
      courses: const [
        (coursId: 'ka', classroomId: 'a', branchId: 'l1'),
        (coursId: 'kb', classroomId: 'b', branchId: 'l1'),
        (coursId: 'kc', classroomId: 'c', branchId: 'l1'),
      ],
      classChapters: const {
        'c3': {'ka': 'x', 'kb': 'y', 'kc': 'z'},
      },
      mine: const {'c6'},
      tones: const {'a': 0, 'b': 1, 'c': 2},
    ),
    chapter: programme.chapter(chapter)!,
    sheet: sheet ?? _sheet,
  );
}

/// Ce que l'adresse retient, sans adresse.
class _Host extends StatefulWidget {
  final ChapterPart part;
  final String? lessonId;
  final VoidCallback onBack;

  const _Host({required this.part, this.lessonId, required this.onBack});

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late ChapterPart _part = widget.part;
  late String? _lesson = widget.lessonId;

  @override
  Widget build(BuildContext context) => ChapterPage(
    part: _part,
    lessonId: _lesson,
    onPart: (p) => setState(() => _part = p),
    onLesson: (l) => setState(() => _lesson = l),
    onBack: widget.onBack,
  );
}

void main() {
  late _Repository repository;
  late _Children children;
  var backs = 0;

  setUpAll(() {
    CaptureBench.realFonts = true;
    registerFallbackValue(_open());
    registerFallbackValue(_open().course);
    registerFallbackValue(
      const TeacherChapterDraft(branchId: 'l1', title: 'x'),
    );
    registerFallbackValue(<LessonBlock>[]);
    registerFallbackValue(
      const Chapitre(id: '', coursId: '', ordre: 0, titre: ''),
    );
  });

  Future<void> show(
    WidgetTester tester, {
    OpenChapter? open,
    Failure? failure,
    ChapterPart part = ChapterPart.lessons,
    String? lesson,
    Size size = const Size(1280, 2400),
    double scale = 1,
    bool writes = true,
  }) async {
    backs = 0;
    repository = _Repository();
    children = _Children();
    final signals = _Signals();
    when(() => signals.watch(any())).thenReturn(() {});
    when(signals.pull).thenAnswer((_) async {});
    when(() => repository.chapter(any(), any())).thenAnswer(
      (_) async => failure != null ? Left(failure) : Right(open ?? _open()),
    );
    when(
      () => repository.markLesson(
        any(),
        any(),
        classroomIds: any(named: 'classroomIds'),
        reason: any(named: 'reason'),
      ),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.setGoal(
        any(),
        any(),
        classroomId: any(named: 'classroomId'),
        reached: any(named: 'reached'),
      ),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.saveContent(any(), any(), any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.deleteChapter(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.saveChapter(any(), any()),
    ).thenAnswer((_) async => const Right((id: 'c3', resourcesKept: true)));
    when(
      () => children.addNote(any(), any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => children.deleteNote(any()),
    ).thenAnswer((_) async => const Right(unit));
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
    var ids = 0;
    await CaptureBench.pump(
      tester,
      MultiBlocProvider(
        key: UniqueKey(),
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider(
            create: (_) => ChapterCubit(
              repository: repository,
              children: children,
              source: signals,
              courseId: 'maths',
              chapterId: 'c3',
              newId: () => 'neuf-${ids++}',
              clock: () => opToday,
            ),
          ),
        ],
        child: _Host(part: part, lessonId: lesson, onBack: () => backs++),
      ),
      size: size,
      textScale: scale,
    );
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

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

  for (final (name, size, scale) in formats) {
    // Une capture montre toute la page : la hauteur suit le contenu.
    final shown = captureFolder.isEmpty ? size : Size(size.width, 2600);
    testWidgets('tient en $name', (tester) async {
      Future<void> check(String key) async {
        expect(tester.takeException(), isNull, reason: '$name $key');
        await CaptureBench.shoot(tester, 'ch_${name}_$key');
        await close(tester);
      }

      for (final part in ChapterPart.values) {
        await show(tester, part: part, size: shown, scale: scale);
        await check(part.name);
      }
      await show(tester, lesson: 'c3-4', size: shown, scale: scale);
      await check('nonredige');
      await show(
        tester,
        open: _open(chapter: 'c6', lessons: 0, sheet: const ChapterSheet()),
        size: shown,
        scale: scale,
      );
      await check('sanslecon');
      for (final part in [ChapterPart.tracking, ChapterPart.preparation]) {
        await show(
          tester,
          open: _open(sheet: const ChapterSheet(refused: true)),
          part: part,
          size: shown,
          scale: scale,
        );
        await check('${part.name}_vide');
      }
      await show(
        tester,
        failure: const NotFoundFailure('x'),
        size: size,
        scale: scale,
      );
      await check('introuvable');
    });

    testWidgets('fenêtres et rédaction tiennent en $name', (tester) async {
      for (final (key, lesson, chapter, label) in [
        ('preparer', null, 'c3', 'Préparer'),
        ('preparer_mien', null, 'c6', 'Préparer'),
        ('nepastraiter', 'c3-4', 'c3', 'Ne pas traiter'),
        ('rediger', 'c3-2', 'c3', 'Rédiger'),
        ('plan', 'c3-4', 'c3', 'Partir d’un plan type'),
      ]) {
        await show(
          tester,
          open: _open(chapter: chapter),
          lesson: lesson,
          size: key == 'rediger' || key == 'plan' ? shown : size,
          scale: scale,
        );
        await tap(tester, find.text(label));
        expect(tester.takeException(), isNull, reason: '$name $key');
        await CaptureBench.shoot(tester, 'ch_${name}_f_$key');
        await close(tester);
      }
    });
  }

  testWidgets('ouvre la leçon où en sont les classes, et la garde', (
    tester,
  ) async {
    await show(tester);
    expect(find.text('Leçon 2, MM3.2 du programme officiel'), findsOneWidget);
    await tap(tester, find.text('Leçon suivante'));
    expect(find.text('Leçon 3, MM3.3 du programme officiel'), findsOneWidget);
    expect(find.text('Motif : manque de temps'), findsNWidgets(2));
    await close(tester);
  });

  testWidgets('les flèches du clavier changent de partie', (tester) async {
    await show(tester);
    await tap(tester, find.text('Suivi des classes'));
    expect(find.text('Objectifs atteints'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Mes notes (1)'), findsOneWidget);
    await close(tester);
  });

  testWidgets('une fraction se lit, la réponse se montre', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester);
    expect(find.textContaining('[['), findsNothing);
    expect(find.bySemanticsLabel(RegExp('1 sur 2')), findsWidgets);
    expect(find.text('Cinq septièmes'), findsNothing);
    await tap(tester, find.byTooltip('Voir la réponse'));
    expect(find.text('Cinq septièmes'), findsOneWidget);
    expect(find.text('Exercice 2'), findsOneWidget);
    await close(tester);
    semantics.dispose();
  });

  testWidgets('ne pas traiter : une classe et un motif, pas moins', (
    tester,
  ) async {
    await show(tester, lesson: 'c3-4');
    await tap(tester, find.text('Ne pas traiter'));
    await tap(tester, find.text('Confirmer'));
    expect(find.text('Choisissez au moins une classe.'), findsOneWidget);
    expect(find.text('Donnez un motif.'), findsOneWidget);
    await tap(tester, find.text('7A').hitTestable().last);
    await tap(tester, find.text('Matériel absent'));
    await tester.enterText(find.byType(TextField), 'Deux semaines perdues');
    await tester.pump();
    await tap(tester, find.text('Confirmer'));
    verify(
      () => repository.markLesson(
        any(),
        'c3-4',
        classroomIds: {'a'},
        reason: 'Deux semaines perdues',
      ),
    ).called(1);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Confirmer'), findsNothing);
    await close(tester);
  });

  testWidgets('une leçon laissée de côté se remet', (tester) async {
    await show(tester, lesson: 'c3-3');
    await tap(tester, find.text('Remettre'));
    verify(
      () => repository.markLesson(any(), 'c3-3', classroomIds: {'a', 'b'}),
    ).called(1);
    expect(find.textContaining('remise au programme en 7A et 7B'), findsOne);
    await close(tester);
  });

  testWidgets('la reprise demandée par la direction se voit', (tester) async {
    await show(
      tester,
      open: _open(
        sheet: const ChapterSheet(
          redo: [
            (lessonId: 'c3-4', classroomId: 'b', message: 'Le matériel est là'),
          ],
        ),
      ),
      lesson: 'c3-4',
    );
    expect(find.textContaining('en 7B : Le matériel est là'), findsOneWidget);
    await tap(tester, find.text('D’accord, je la reprends'));
    verify(
      () => repository.markLesson(any(), 'c3-4', classroomIds: {'b'}),
    ).called(1);
    await close(tester);
  });

  testWidgets('un objectif se coche par classe', (tester) async {
    await show(tester, part: ChapterPart.tracking);
    await tap(
      tester,
      find.bySemanticsLabel('Résoudre un problème en autonomie, 7A'),
    );
    verify(
      () => repository.setGoal(any(), 'g2', classroomId: 'a', reached: true),
    ).called(1);
    await close(tester);
  });

  testWidgets('la rédaction s\'enregistre après une pause', (tester) async {
    await show(tester);
    await tap(tester, find.text('Rédiger'));
    await tester.enterText(find.byType(TextField).first, 'Au marché');
    await tester.pump(const Duration(seconds: 1));
    final sent =
        verify(
              () => repository.saveContent(any(), 'c3-2', captureAny()),
            ).captured.single
            as List<LessonBlock>;
    expect(sent.first.text, 'Au marché');
    expect(sent.length, _blocks.length);
    expect(sent[8].answer, 'Cinq septièmes');
    await tap(tester, find.text('Terminer'));
    verifyNever(() => repository.saveContent(any(), any(), any()));
    expect(find.text('Rédiger'), findsOneWidget);
    await close(tester);
  });

  testWidgets('un bloc supprimé se remet à sa place', (tester) async {
    await show(tester);
    await tap(tester, find.text('Rédiger'));
    await tap(tester, find.byTooltip('Supprimer le bloc'));
    expect(find.text('Bloc supprimé'), findsOneWidget);
    await tap(tester, find.text('Remettre'));
    await tap(tester, find.text('Terminer'));
    verifyNever(() => repository.saveContent(any(), any(), any()));
    await close(tester);
  });

  testWidgets('quitter en pleine phrase garde le texte', (tester) async {
    await show(tester);
    await tap(tester, find.text('Rédiger'));
    await tester.enterText(find.byType(TextField).first, 'Au marché');
    await close(tester);
    verify(() => repository.saveContent(any(), 'c3-2', any())).called(1);
  });

  testWidgets('un plan type laissé tel quel ne s\'enregistre pas', (
    tester,
  ) async {
    await show(tester, lesson: 'c3-4');
    await tap(tester, find.text('Partir d’un plan type'));
    expect(find.text('Situation de départ'), findsOneWidget);
    await tap(tester, find.text('Terminer'));
    verifyNever(() => repository.saveContent(any(), any(), any()));
    expect(find.text('Partir d’un plan type'), findsOneWidget);
    await close(tester);
  });

  testWidgets('un chapitre de l\'école garde titre, leçons et période', (
    tester,
  ) async {
    await show(tester);
    await tap(tester, find.text('Préparer'));
    expect(
      find.textContaining('L’école fixe sa place et sa période : 2ème période'),
      findsOneWidget,
    );
    expect(find.text('Supprimer le chapitre'), findsNothing);
    expect(find.text('Une leçon par ligne'), findsNothing);
    await tap(tester, find.byTooltip('Retirer la ressource'));
    await tap(tester, find.text('Enregistrer'));
    final sent =
        verify(
              () => repository.saveChapter(any(), captureAny()),
            ).captured.single
            as TeacherChapterDraft;
    expect(sent.id, 'c3');
    expect(sent.goals, [for (final g in _sheet.goals) g.text]);
    expect(sent.strategies, _sheet.strategies);
    expect(sent.removedResources, ['r1']);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    await close(tester);
  });

  testWidgets('une leçon rédigée ne se retire pas', (tester) async {
    await show(
      tester,
      open: _open(
        chapter: 'c6',
        sheet: const ChapterSheet(contents: {'c6-4': _blocks}),
      ),
    );
    await tap(tester, find.text('Préparer'));
    await tester.enterText(
      find.widgetWithText(
        TextField,
        'Leçon 1 de Statistique\n'
        'Leçon 2 de Statistique\n'
        'Leçon 3 de Statistique\n'
        'Leçon 4 de Statistique',
      ),
      'Leçon 1 de Statistique',
    );
    await tester.pump();
    await tap(tester, find.text('Enregistrer'));
    expect(find.textContaining('Une des leçons retirées sert'), findsOne);
    verifyNever(() => repository.saveChapter(any(), any()));
    await close(tester);
  });

  testWidgets('son propre chapitre se supprime, puis on revient au cours', (
    tester,
  ) async {
    await show(
      tester,
      open: _open(chapter: 'c6', sheet: const ChapterSheet()),
    );
    await tap(tester, find.text('Préparer'));
    await tap(tester, find.text('Supprimer le chapitre'));
    await tap(tester, find.text('Supprimer').hitTestable());
    verify(() => repository.deleteChapter('c3')).called(1);
    expect(backs, 1);
    await close(tester);
  });

  testWidgets('une note s\'ajoute et se supprime', (tester) async {
    await show(tester, part: ChapterPart.preparation);
    await tap(tester, find.text('Ajouter'));
    await tester.enterText(find.byType(TextField), 'À revoir');
    await tester.pump();
    await tap(tester, find.text('Enregistrer'));
    final chapter =
        verify(() => children.addNote(captureAny(), 'À revoir')).captured.single
            as Chapitre;
    expect((chapter.id, chapter.coursId), ('x', 'ka'));
    expect(find.byType(TextField), findsNothing);
    await tap(tester, find.byTooltip('Supprimer la note'));
    verify(() => children.deleteNote('n1')).called(1);
    await close(tester);
  });

  testWidgets('sans le droit d\'écrire, tout se lit et rien ne change', (
    tester,
  ) async {
    await show(tester, lesson: 'c3-4', writes: false);
    for (final label in [
      'Préparer',
      'Ne pas traiter',
      'Partir d’un plan type',
    ]) {
      expect(find.text(label), findsNothing);
    }
    expect(find.text('Cette leçon n’est pas encore rédigée.'), findsOneWidget);
    await close(tester);
  });
}
