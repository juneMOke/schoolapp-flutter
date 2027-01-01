import 'package:school_app_flutter/features/academics/presentation/pages/evaluations_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Left, Right, unit;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/create_evaluation_request.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/note_eleve.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/saisir_note_request.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_fiche.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_step.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_cadre.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/publication_context.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/sujet_question.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/evaluation_gesture_repository.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/get_notes_eleves_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/saisir_note_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/create_evaluations_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/update_evaluation_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/get_copie_log_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/log_copie_diffusion_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/resend_sujet_without_max_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/get_evaluation_sujet_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/publication_usecases.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/save_evaluation_sujet_usecase.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/copie/copie_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/eval_detail/eval_detail_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/publication/publication_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/saisie_notes_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_cubit.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/evaluation_tools.dart';
import 'package:school_app_flutter/features/academics/presentation/pages/evaluation_page.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/mark_cells.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';

import '../../../helpers/capture_bench.dart';
import 'suivi_fixture.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _GetSujet extends Mock implements GetEvaluationSujetUseCase {}

class _GetNotes extends Mock implements GetNotesElevesUseCase {}

class _SaveSujet extends Mock implements SaveEvaluationSujetUseCase {}

class _Resend extends Mock implements ResendSujetWithoutMaxUseCase {}

class _GetLog extends Mock implements GetCopieLogUseCase {}

class _Log extends Mock implements LogCopieDiffusionUseCase {}

class _Context extends Mock implements GetPublicationContextUseCase {}

class _Publish extends Mock implements PublishEvaluationUseCase {}

class _Withdraw extends Mock implements WithdrawPublicationUseCase {}

class _Saisir extends Mock implements SaisirNoteUseCase {}

class _Gestures extends Mock implements EvaluationGestureRepository {}

const _sujet = EvaluationSujet(
  cadre: EvaluationCadre(
    dureeMinutes: 45,
    programme: ['Les fractions'],
    consignes: 'Calculatrice interdite.',
  ),
  questions: [
    SujetQuestion(
      id: 'q1',
      enonce: 'Simplifie la fraction 12/18.',
      points: 8,
      reponseAttendue: '2/3',
    ),
    SujetQuestion(
      id: 'q2',
      enonce: 'Range ces nombres du plus petit au plus grand.',
      points: 12,
    ),
  ],
);

void main() {
  setUpAll(() => CaptureBench.realFonts = true);

  late _Gestures gestures;
  late _Saisir saisir;
  late _Context publication;
  late _GetSujet getSujet;
  late List<SaisirNoteRequest> saved;
  late List<(String, CreateEvaluationRequest)> created;
  late List<List<SujetQuestion>> writtenSubjects;
  late EvaluationsCubit cubit;
  late Map<String, (StatutNote, double?)> notes;
  late Map<String, String> refusals;
  void Function()? onSent;
  var ids = 0;
  var pulls = 0;

  setUpAll(() {
    registerFallbackValue(
      SaisirNoteRequest.forStatut(studentId: 'x', statut: StatutNote.enAttente),
    );
    registerFallbackValue(
      EvaluationFiche.journaliere(
        type: TypeEvaluation.interro,
        date: DateTime.utc(2026),
        poids: 1,
        sousPeriodeId: 'p',
      ),
    );
  });

  setUp(() {
    gestures = _Gestures();
    saisir = _Saisir();
    publication = _Context();
    getSujet = _GetSujet();
    saved = [];
    created = [];
    writtenSubjects = [];
    notes = {};
    refusals = {};
    pulls = 0;
    onSent = null;
    ids = 0;
    when(
      () => gestures.saveFiche(any(), any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => gestures.setAnnoncee(any(), annoncee: any(named: 'annoncee')),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => publication(any()),
    ).thenAnswer((_) async => const Right(PublicationContext()));
    when(() => getSujet(any())).thenAnswer((_) async => const Right(_sujet));
    // L'échec suffit : la ligne reçoit son issue, on lit la demande.
    when(() => saisir(any(), any())).thenAnswer((call) async {
      saved.add(call.positionalArguments[1] as SaisirNoteRequest);
      return const Left(StorageFailure());
    });
    final getNotes = _GetNotes();
    when(() => getNotes(any())).thenAnswer(
      (_) async => Right([
        for (final (i, (last, first)) in const [
          ('BOPE', 'Glody'),
          ('ELONGO', 'Merveille'),
          ('KABANGA', 'Jean-Philippe'),
          ('KALALA', 'Grâce'),
        ].indexed)
          NoteEleve(
            studentId: 's$i',
            firstName: first,
            lastName: last,
            middleName: 'ILUNGA',
            statut: notes['s$i']?.$1,
            pointsObtenus: notes['s$i']?.$2,
            rejectionReason: refusals['s$i'],
          ),
      ]),
    );
    final getLog = _GetLog();
    when(() => getLog(any())).thenAnswer((_) async => const Right([]));
    final getIt = GetIt.instance;
    getIt
      ..registerFactory<EvalDetailBloc>(
        () => EvalDetailBloc(
          getEvaluationSujetUseCase: getSujet,
          getNotesElevesUseCase: getNotes,
          saveEvaluationSujetUseCase: _SaveSujet(),
          resendSujetWithoutMaxUseCase: _Resend(),
        ),
      )
      ..registerFactory<CopieBloc>(
        () => CopieBloc(
          getCopieLogUseCase: getLog,
          logCopieDiffusionUseCase: _Log(),
        ),
      )
      ..registerFactory<PublicationBloc>(
        () => PublicationBloc(
          getPublicationContextUseCase: publication,
          publishEvaluationUseCase: _Publish(),
          withdrawPublicationUseCase: _Withdraw(),
        ),
      )
      ..registerFactory<SaisieNotesBloc>(
        () => SaisieNotesBloc(
          getNotesElevesUseCase: getNotes,
          saisirNoteUseCase: saisir,
        ),
      );
  });

  tearDown(() => GetIt.instance.reset());

  late EvaluationTools shared;

  Widget host(
    String id, {
    EvaluationStep? step,
    List<CourseTracking>? courses,
    List<String> permissions = const [
      'academics.grade.read',
      'academics.grade.write',
      'academics.evaluation.publish',
    ],
  }) {
    final all = courses ?? suiviCourses;
    cubit = EvaluationsCubit(
      read: () async => Right(all),
      pull: () async {
        pulls++;
        return null;
      },
      schoolToday: () => suiviToday,
      mainResource: 'x',
    )..emit(suiviReady.copyWith(courses: all, evaluationId: id, step: step));
    addTearDown(cubit.close);
    final auth = _Auth();
    when(() => auth.state).thenReturn(
      AuthState(status: AuthStatus.authenticated, permissions: permissions),
    );
    final tools = EvaluationTools(
      readSujet: (_) async => const Right(_sujet),
      create: CreateEvaluationsUseCase(
        create: (coursId, request) async {
          created.add((coursId, request));
          return Right(
            Evaluation(
              id: 'ev-$coursId',
              coursId: coursId,
              type: request.type,
              date: request.date,
              maxPoints: request.maxPoints,
              poids: request.poids ?? 1,
            ),
          );
        },
        saveSujet: (_, {required cadre, required questions}) async {
          writtenSubjects.add(questions);
          return const Right(_sujet);
        },
        newId: () => 'g${ids++}',
      ),
      update: UpdateEvaluationUseCase(
        gestures: gestures,
        saveSujet: (_, {required cadre, required questions, maxPoints}) async {
          writtenSubjects.add(questions);
          return const Right(_sujet);
        },
      ),
      days: (_, _) async => [
        for (final d in [11, 12, 13]) DateTime.utc(2026, 6, d),
      ],
      newId: () => 'n${ids++}',
      watchSends: (listener) {
        onSent = listener;
        return () => onSent = null;
      },
    );
    shared = tools;
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<EvaluationsCubit>.value(value: cubit),
      ],
      child: BlocBuilder<EvaluationsCubit, EvaluationsState>(
        builder: (context, state) => state.evaluation == null
            ? const SizedBox()
            : EvaluationPage(
                item: state.evaluation!,
                today: state.today,
                step: state.step,
                all: state.courses,
                tools: tools,
                onBack: cubit.closeEvaluation,
              ),
      ),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> open(WidgetTester tester, Widget page) async {
    await CaptureBench.pump(tester, page);
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await settle(tester);
  }

  TrackedEvaluation eval(String id) =>
      suiviCourses.first.evaluations.firstWhere((e) => e.id == id);

  test('chaque évaluation s’ouvre sur ce qui reste à faire', () {
    expect(
      [
        for (final id in ['e1', 'e2', 'e3', 'e4', 'e5'])
          EvaluationStep.of(eval(id), suiviToday),
      ],
      [
        EvaluationStep.notes,
        EvaluationStep.publication,
        EvaluationStep.notes,
        EvaluationStep.sujet,
        EvaluationStep.sujet,
      ],
    );
  });

  group('les notes', () {
    Finder field(int i) => find.descendant(
      of: find.byType(MarkField).at(i),
      matching: find.byType(TextField),
    );

    testWidgets('fermées avant le jour de l’épreuve', (tester) async {
      await open(tester, host('e4', step: EvaluationStep.notes));
      expect(find.textContaining("L'épreuve a lieu le"), findsOneWidget);
      expect(tester.widget<TextField>(field(0)).enabled, isFalse);
      expect(find.text('Enregistrer'), findsNothing);
      expect(find.text('Saisir les notes'), findsNothing);
    });

    testWidgets('au demi-point ; une ancienne note reste valable', (
      tester,
    ) async {
      notes = {'s1': (StatutNote.notee, 7.25)};
      await open(tester, host('e3'));
      await tester.enterText(field(0), '7,3');
      await settle(tester);
      expect(find.textContaining('1 note à revoir'), findsOneWidget);
      await tester.enterText(field(0), '7,5');
      await settle(tester);
      expect(find.textContaining('à revoir'), findsNothing);
      await tap(tester, find.text('Enregistrer'));
      expect(
        [for (final r in saved) (r.studentId, r.pointsObtenus)],
        [('s0', 7.5)],
      );
      expect(saved.single.motifCorrection, isNull);
    });

    testWidgets('maximum changé : le refus se lit, la note se retape', (
      tester,
    ) async {
      notes = {'s0': (StatutNote.notee, 7)};
      refusals = {'s0': 'MAX_CHANGED'};
      await open(tester, host('e3'));
      expect(find.text('Le maximum a changé : 7 à ressaisir'), findsOneWidget);
      expect(find.textContaining("1 note n'a pas été prise"), findsOneWidget);
      // Le nouveau maximum se tire aussitôt, une seule fois.
      expect(pulls, 1);
      expect(tester.widget<TextField>(field(0)).controller?.text, isEmpty);
      // La même note se retape.
      await tester.enterText(field(0), '7');
      await settle(tester);
      await tap(tester, find.text('Enregistrer'));
      expect([for (final r in saved) r.pointsObtenus], [7]);
      expect(pulls, 1);
    });

    testWidgets('corriger une note publiée demande un motif', (tester) async {
      notes = {'s0': (StatutNote.notee, 8)};
      await open(tester, host('e1'));
      await tester.enterText(field(0), '9');
      await tester.enterText(field(1), '6');
      await settle(tester);
      await tap(tester, find.text('Corriger'));
      expect(saved, isEmpty);
      expect(find.text('Corriger une note publiée'), findsOneWidget);
      await tap(tester, find.text('Corriger').last);
      expect(find.text('Écrivez un motif.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'Erreur de report');
      await settle(tester);
      expect(find.text('Écrivez un motif.'), findsNothing);
      await tap(tester, find.text('Corriger').last);
      final reasons = {for (final r in saved) r.studentId: r.motifCorrection};
      // L'élève noté pour la première fois n'est pas une correction.
      expect(reasons, {'s0': 'Erreur de report', 's1': null});
    });

    testWidgets('Précédent du navigateur demande avant de perdre une saisie', (
      tester,
    ) async {
      final auth = _Auth();
      when(() => auth.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          permissions: ['academics.grade.read', 'academics.grade.write'],
        ),
      );
      host('e3');
      final router = GoRouter(
        initialLocation: '/ev?cours=k7a&evaluation=e3&etape=notes',
        routes: [
          GoRoute(
            path: '/ev',
            builder: (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: auth),
                BlocProvider<EvaluationsCubit>.value(value: cubit),
              ],
              child: EvaluationsPage(tools: shared),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      String? shown() => router.state.uri.queryParameters['evaluation'];
      tester.view
        ..physicalSize = const Size(1440, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('fr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      );
      await settle(tester);
      await tester.enterText(field(0), '9');
      await tester.pump();

      router.go('/ev?cours=k7a');
      await settle(tester);
      expect(find.byType(MarkField), findsWidgets);
      await tap(tester, find.text('Continuer la saisie'));
      expect(shown(), 'e3');
      expect(tester.widget<TextField>(field(0)).controller!.text, '9');

      router.go('/ev?cours=k7a');
      await settle(tester);
      await tap(tester, find.text('Abandonner'));
      expect(find.byType(MarkField), findsNothing);
      expect(shown(), isNull);
    });

    testWidgets('changer d’étape garde la saisie', (tester) async {
      await open(tester, host('e3'));
      await tester.enterText(field(0), '9');
      cubit.showStep(EvaluationStep.sujet);
      await settle(tester);
      cubit.showStep(EvaluationStep.notes);
      await settle(tester);
      expect(tester.widget<TextField>(field(0)).controller!.text, '9');
    });

    testWidgets('sans le droit de lire les notes, la grille reste fermée', (
      tester,
    ) async {
      await open(
        tester,
        host('e3', permissions: const ['academics.grade.write']),
      );
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Accès refusé'), findsOneWidget);
      expect(find.text('Enregistrer'), findsNothing);
    });

    testWidgets('un compte en lecture ne saisit rien', (tester) async {
      await open(
        tester,
        host('e3', permissions: const ['academics.grade.read']),
      );
      expect(tester.widget<TextField>(field(0)).enabled, isFalse);
      expect(find.text('Enregistrer'), findsNothing);
      expect(find.text('Date et barème'), findsNothing);
    });
  });

  group('la publication', () {
    testWidgets('attend l’envoi des notes, puis s’ouvre', (tester) async {
      when(() => publication(any())).thenAnswer(
        (_) async => const Right(PublicationContext(notesPending: true)),
      );
      await open(tester, host('e2'));
      expect(find.text('Toutes les notes sont saisies.'), findsNothing);
      when(
        () => publication(any()),
      ).thenAnswer((_) async => const Right(PublicationContext()));
      onSent!();
      await settle(tester);
      expect(find.text('Toutes les notes sont saisies.'), findsOneWidget);
    });

    testWidgets('un brouillon s’annonce', (tester) async {
      await open(tester, host('e5', step: EvaluationStep.publication));
      expect(find.text("Annoncez d'abord l'évaluation."), findsOneWidget);
      await tap(tester, find.text('Annoncer').last);
      verify(() => gestures.setAnnoncee('e5', annoncee: true)).called(1);
    });
  });

  testWidgets('le sujet montre le chapitre choisi à la création', (
    tester,
  ) async {
    await open(tester, host('e5', step: EvaluationStep.sujet));
    expect(find.text('Non précisé'), findsNothing);
  });

  testWidgets('date et barème : la fiche part, le sujet intact reste', (
    tester,
  ) async {
    await open(tester, host('e4'));
    await tap(tester, find.text('Date et barème'));
    expect(find.text("Modifier l'évaluation"), findsOneWidget);
    await tap(tester, find.text('sam. 13 juin'));
    for (var i = 0; i < 3; i++) {
      await tap(tester, find.text('Continuer'));
    }
    await tap(tester, find.text('Enregistrer'));
    final fiche =
        verify(() => gestures.saveFiche('e4', captureAny())).captured.single
            as EvaluationFiche;
    expect(fiche.date, DateTime.utc(2026, 6, 13));
    expect(fiche.titre, 'Interrogation sur les angles');
    expect(fiche.sousPeriodeId, 'p4');
    expect(writtenSubjects, isEmpty);
  });

  testWidgets('donner à une autre classe crée un brouillon lié', (
    tester,
  ) async {
    await open(tester, host('e4'));
    await tap(tester, find.text('Donner à une autre classe'));
    await tap(tester, find.text('ven. 12 juin'));
    await tap(tester, find.byType(SwitchListTile));
    await tap(tester, find.text("Créer l'évaluation"));
    final (coursId, request) = created.single;
    expect(coursId, 'k7b');
    expect(request.sourceEvaluationId, 'e4');
    expect((request.brouillon, request.variante), (true, true));
    expect(request.chapitreIds, ['k7b-c1']);
    expect([for (final q in writtenSubjects.single) q.points], [12, 8]);
    expect(
      writtenSubjects.single.map((q) => q.id),
      isNot(contains(anyOf('q1', 'q2'))),
    );
  });

  for (final (name, size, scale) in [
    ('tel', const Size(360, 740), 1.0),
    ('tel13', const Size(360, 740), 1.3),
    ('paysage', const Size(740, 360), 1.0),
    ('t7', const Size(600, 960), 1.0),
    ('t10', const Size(800, 1280), 1.0),
    ('poste', const Size(1440, 1100), 1.0),
    ('poste13', const Size(1440, 900), 1.3),
    ('grand', const Size(1920, 1080), 1.0),
  ]) {
    testWidgets('les étapes tiennent en $name', (tester) async {
      notes = {
        's0': (StatutNote.notee, 14),
        's1': (StatutNote.notee, 7.5),
        's2': (StatutNote.absentJustifie, null),
      };
      for (final (shot, id, step) in [
        ('sujet', 'e4', EvaluationStep.sujet),
        ('copie', 'e4', EvaluationStep.copie),
        ('notes', 'e3', EvaluationStep.notes),
        ('avant', 'e4', EvaluationStep.notes),
        ('publiee', 'e1', EvaluationStep.notes),
        ('publier', 'e2', EvaluationStep.publication),
        ('brouillon', 'e5', EvaluationStep.publication),
      ]) {
        await CaptureBench.pump(
          tester,
          host(id, step: step),
          size: size,
          textScale: scale,
        );
        await settle(tester);
        expect(tester.takeException(), isNull, reason: '$name $shot');
        await CaptureBench.shoot(tester, 'ev_${name}_$shot');
        if (shot == 'sujet') {
          await tap(tester, find.text('Modifier'));
          expect(tester.takeException(), isNull, reason: '$name redaction');
          await CaptureBench.shoot(tester, 'ev_${name}_redaction');
        }
        await tester.pumpWidget(const SizedBox());
      }
      refusals = {'s0': 'MAX_CHANGED', 's1': 'PERIODE_CLOSE'};
      await CaptureBench.pump(
        tester,
        host('e3', step: EvaluationStep.notes),
        size: size,
        textScale: scale,
      );
      await settle(tester);
      expect(tester.takeException(), isNull, reason: '$name refusees');
      await CaptureBench.shoot(tester, 'ev_${name}_refusees');
      await tester.pumpWidget(const SizedBox());
      refusals = {};
      for (final (shot, label) in [
        ('bareme', 'Date et barème'),
        ('donner', 'Donner à une autre classe'),
      ]) {
        await CaptureBench.pump(
          tester,
          host('e4'),
          size: size,
          textScale: scale,
        );
        await settle(tester);
        await tap(tester, find.text(label));
        expect(tester.takeException(), isNull, reason: '$name $shot');
        await CaptureBench.shoot(tester, 'ev_${name}_$shot');
        await tester.pumpWidget(const SizedBox());
      }
    });
  }
}
