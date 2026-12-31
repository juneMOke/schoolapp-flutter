import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Left, Right;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/school_programmes/data/school_programmes_wire.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/untreated_lesson.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/cubit/school_programmes_cubit.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/pages/school_programmes_page.dart';

import '../../helpers/capture_bench.dart';
import 'programmes_fixture.dart';

class _Programmes extends MockCubit<SchoolProgrammesState>
    implements SchoolProgrammesCubit {}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late _Programmes cubit;

  setUpAll(() {
    CaptureBench.realFonts = true;
    registerFallbackValue(opDetail);
    registerFallbackValue(opUntreated.waiting.first);
    registerFallbackValue(UntreatedDecision.accepted);
    registerFallbackValue(<({String id, String? periodId})>[]);
    registerFallbackValue((
      branchId: '',
      title: '',
      periodId: null,
      lessons: <({String? id, String title, String? goal, String? code})>[],
    ));
  });

  Widget page(SchoolProgrammesState state) {
    cubit = _Programmes();
    when(() => cubit.state).thenReturn(state);
    when(() => cubit.today).thenReturn(opToday);
    when(cubit.load).thenAnswer((_) async {});
    when(cubit.reload).thenAnswer((_) async {});
    when(() => cubit.read(any())).thenAnswer((_) async => Right(opDetail));
    when(() => cubit.changes(any())).thenAnswer(
      (_) async => Right([
        OrderChange(
          at: DateTime.utc(2027, 1, 10),
          by: 'M. Mbuyi',
          message: 'On avance les équations',
        ),
      ]),
    );
    final auth = _Auth();
    when(() => auth.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        permissions: ['academics.programme.manage'],
      ),
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<SchoolProgrammesCubit>.value(value: cubit),
      ],
      child: const SchoolProgrammesPage(),
    );
  }

  final ready = SchoolProgrammesState(
    load: ProgrammesLoad.ready,
    overview: opOverview,
    untreatedLoad: ProgrammesLoad.ready,
    untreated: opUntreated,
  );
  final open = ready.copyWith(
    programmeId: () => 'maths',
    detail: () => opDetail,
    detailLoad: ProgrammesLoad.ready,
  );
  ProgrammeDetail detailWith(List<Map<String, Object?>> chapters) =>
      SchoolProgrammesWire.detail(detailJson(chapters: chapters));

  final screens = {
    'liste': ready,
    'retard': ready.copyWith(view: ProgrammesView.late),
    'nontraitees': ready.copyWith(view: ProgrammesView.untreated),
    'programme': open,
    'ordre': open.copyWith(ordering: true),
    'sanschapitre': open.copyWith(detail: () => detailWith([])),
    'vide': ready.copyWith(
      overview: const ProgrammesOverview(
        levels: [ProgrammeLevel(id: 'n7', name: '7e CTEB')],
      ),
    ),
    'charge': const SchoolProgrammesState(),
    'panne': const SchoolProgrammesState(
      load: ProgrammesLoad.failure,
      failure: NetworkFailure(),
    ),
  };

  const formats = [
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

  Future<void> show(
    WidgetTester tester,
    SchoolProgrammesState state, {
    Size size = const Size(1280, 1800),
    double scale = 1,
  }) => CaptureBench.pump(tester, page(state), size: size, textScale: scale);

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
        await CaptureBench.shoot(tester, 'op_${name}_$key');
        await close(tester);
      }
    });

    testWidgets('les fenêtres tiennent en $name', (tester) async {
      final popins = {
        'apercu': (ready, find.byTooltip('Voir Mathématiques')),
        'chapitre': (open, find.byTooltip('Voir Fractions')),
        'chapitreprof': (open, find.byTooltip('Voir Statistique')),
        'nouveau': (open, find.text('Ajouter un chapitre')),
        'historique': (open, find.textContaining('Ordre changé')),
        'reprise': (
          ready.copyWith(view: ProgrammesView.untreated),
          find.text('Faire reprendre'),
        ),
      };
      for (final MapEntry(:key, value: (state, opener)) in popins.entries) {
        await show(tester, state, size: size, scale: scale);
        await tap(tester, opener);
        expect(tester.takeException(), isNull, reason: '$name $key');
        await CaptureBench.shoot(tester, 'op_${name}_f_$key');
        await close(tester);
      }
    });
  }

  testWidgets('une classe en retard se lit en rouge, et la ligne s\'ouvre', (
    tester,
  ) async {
    await show(tester, ready);
    expect(find.bySemanticsLabel(RegExp('6 %.*En retard')), findsOneWidget);
    expect(find.text('Pas commencé'), findsWidgets);
    await tap(tester, find.text('Ouvrir'));
    verify(() => cubit.openProgramme('maths')).called(1);
    await close(tester);
  });

  testWidgets('sans chapitre libre, l\'ordre ne se change plus', (
    tester,
  ) async {
    await show(
      tester,
      open.copyWith(
        detail: () => detailWith([
          chapterJson('c1', 1, 'Un', 'p1', started: ['a'], state: 'TERMINE'),
          chapterJson('c2', 2, 'Deux', 'p2', started: ['a'], state: 'EN_COURS'),
        ]),
      ),
    );
    expect(find.text('Changer l’ordre'), findsNothing);
    expect(find.textContaining('ne peut plus changer'), findsOneWidget);
    await close(tester);
  });

  testWidgets('changer l\'ordre : déplacer, relire, enregistrer', (
    tester,
  ) async {
    await show(tester, open.copyWith(ordering: true));
    final saved = ProgrammeDetail(summary: opDetail.summary, revision: 5);
    when(
      () => cubit.saveOrder(
        any(),
        chapters: any(named: 'chapters'),
        message: any(named: 'message'),
      ),
    ).thenAnswer((_) async => Right(saved));
    expect(find.byTooltip('Monter Fractions'), findsNothing);
    expect(find.text('Aucun changement'), findsOneWidget);
    await tap(tester, find.byTooltip('Monter Statistique'));
    expect(find.text('1 chapitre déplacé'), findsOneWidget);
    expect(find.text('Avant : chapitre 6'), findsOneWidget);
    await CaptureBench.shoot(tester, 'op_ordre_deplace');
    await tap(tester, find.text('Enregistrer'));
    expect(find.text('Enregistrer le nouvel ordre ?'), findsOneWidget);
    expect(find.text('Mme Kashala Ngalula'), findsOneWidget);
    await CaptureBench.shoot(tester, 'op_ordre_confirme');
    await tester.enterText(find.byType(TextField), 'On avance');
    await tap(tester, find.text('Enregistrer').last);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    final chapters =
        verify(
              () => cubit.saveOrder(
                any(),
                chapters: captureAny(named: 'chapters'),
                message: 'On avance',
              ),
            ).captured.single
            as List<({String id, String? periodId})>;
    expect(chapters.map((c) => c.id), ['c1', 'c2', 'c3', 'c4', 'c6', 'c5']);
    verify(() => cubit.apply(saved, touched: {'c6'})).called(1);
    await close(tester);
  });

  testWidgets('glisser un chapitre au-dessus de son voisin', (tester) async {
    await show(tester, open.copyWith(ordering: true));
    final handles = find.byIcon(Icons.drag_indicator_rounded);
    expect(handles, findsNWidgets(3));
    final gesture = await tester.startGesture(tester.getCenter(handles.last));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 8; i++) {
      await gesture.moveBy(const Offset(0, -15));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Avant : chapitre 6'), findsOneWidget);
    await close(tester);
  });

  testWidgets('un chapitre neuf : ce qui manque, puis l\'envoi', (
    tester,
  ) async {
    await show(tester, open);
    await tap(tester, find.text('Ajouter un chapitre'));
    await tap(tester, find.text('Ajouter'));
    expect(find.text('Donnez un titre au chapitre.'), findsOneWidget);
    expect(find.text('Écrivez au moins une leçon.'), findsOneWidget);
    expect(find.text('Choisissez une branche.'), findsOneWidget);
    // Le même titre, dans une autre branche, reste permis.
    await tester.enterText(find.byType(TextField).first, 'Fractions');
    await tester.pumpAndSettle();
    expect(find.text('Ce chapitre existe déjà.'), findsNothing);
    verifyNever(() => cubit.saveChapter(any(), draft: any(named: 'draft')));
    await close(tester);
  });

  testWidgets('un chapitre neuf garde les longueurs du serveur', (
    tester,
  ) async {
    await show(tester, open);
    await tap(tester, find.text('Ajouter un chapitre'));
    await tester.enterText(find.byType(TextField).first, 'a' * 300);
    await tester.enterText(find.byType(TextField).last, 'b' * 256);
    await tap(tester, find.text('Ajouter'));
    final title = tester.widget<TextField>(find.byType(TextField).first);
    expect(title.controller!.text, hasLength(255));
    expect(
      find.text('Une leçon ne dépasse pas 255 caractères.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField).last, 'Leçon\n' * 101);
    await tester.pumpAndSettle();
    expect(find.text('Un chapitre a au plus 100 leçons.'), findsOneWidget);
    await close(tester);
  });

  testWidgets('modifier : une leçon déjà vue ne se retire pas', (tester) async {
    final saved = ProgrammeDetail(summary: opDetail.summary, revision: 5);
    await show(tester, open);
    when(
      () => cubit.saveChapter(
        any(),
        chapterId: any(named: 'chapterId'),
        draft: any(named: 'draft'),
      ),
    ).thenAnswer((_) async => Right(saved));
    await tap(tester, find.byTooltip('Voir Fractions'));
    await tap(tester, find.text('Modifier'));
    await CaptureBench.shoot(tester, 'op_modifier');
    // Trois des quatre leçons sont déjà touchées par une classe.
    expect(find.byTooltip('Retirer cette leçon'), findsOneWidget);
    expect(find.text('Supprimer ce chapitre'), findsNothing);
    await tap(tester, find.byTooltip('Retirer cette leçon'));
    await tap(tester, find.text('Enregistrer'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    final draft =
        verify(
              () => cubit.saveChapter(
                any(),
                chapterId: 'c3',
                draft: captureAny(named: 'draft'),
              ),
            ).captured.single
            as ChapterDraft;
    expect(draft.lessons.map((l) => l.id), ['c3-1', 'c3-2', 'c3-3']);
    expect(draft.lessons.first.goal, 'Comprendre la notion');
    expect(draft.periodId, 'p2');
    await close(tester);
  });

  testWidgets('supprimer un chapitre qui sert : le refus parle du chapitre', (
    tester,
  ) async {
    await show(tester, open);
    when(() => cubit.deleteChapter(any(), any())).thenAnswer(
      (_) async => const Left(
        ApiValidationFailure(
          code: ApiErrorCode.unprocessable,
          detailCode: 'LECON_IN_USE',
        ),
      ),
    );
    await tap(tester, find.byTooltip('Voir Proportionnalité'));
    await tap(tester, find.text('Modifier'));
    await tap(tester, find.text('Supprimer ce chapitre'));
    await tap(tester, find.text('Supprimer'));
    expect(find.textContaining('Ce chapitre sert déjà'), findsOneWidget);
    expect(find.textContaining('Une des leçons retirées'), findsNothing);
    await close(tester);
  });

  testWidgets('accepter un motif', (tester) async {
    await show(tester, ready.copyWith(view: ProgrammesView.untreated));
    when(
      () => cubit.decide(any(), any(), message: any(named: 'message')),
    ).thenAnswer((_) async => null);
    await tap(tester, find.text('Accepter'));
    verify(
      () => cubit.decide(opUntreated.waiting.first, UntreatedDecision.accepted),
    ).called(1);
    expect(find.text('Motif accepté'), findsOneWidget);
    await close(tester);
  });
}
