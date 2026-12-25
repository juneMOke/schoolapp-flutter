import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_skeleton.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_closure_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

import '../../../test_helpers/reference_formats.dart';
import '../fixtures/results_fixtures.dart';
import 'results_dashboard_harness.dart';

void main() {
  late ResultsDashboardHarness h;

  setUpAll(ResultsDashboardHarness.registerFallbacks);
  setUp(() => h = ResultsDashboardHarness()..setUp());
  tearDown(() => h.tearDown());

  for (final format in kReferenceFormats) {
    testWidgets('tient sans débordement — $format', (tester) async {
      await h.pump(tester, size: format.size, textScale: format.textScale);
      expect(tester.takeException(), isNull);
      expect(
        find.text('Remplissage des notes · 5ème période (P5)'),
        findsOneWidget,
      );
    });
  }

  for (final view in const ['statistiques', 'cloture']) {
    for (final format in kReferenceFormats) {
      testWidgets('$view tient sans débordement — $format', (tester) async {
        await h.pump(
          tester,
          size: format.size,
          textScale: format.textScale,
          query: 'vue=$view',
        );
        // Toute la page, pas seulement ce qui tient à l'écran.
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -1200),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('CPL : la frise à plat tient au téléphone', (tester) async {
    await h.tearDown();
    h = ResultsDashboardHarness()..setUp(dashboard: cplDashboard);
    await h.pump(tester, size: const Size(360, 740), textScale: 1.3);
    expect(tester.takeException(), isNull);
    expect(find.text('E4'), findsWidgets);
  });

  for (final view in const ['', 'vue=statistiques', 'vue=cloture']) {
    testWidgets('CPL : jamais « période » à l’écran — $view', (tester) async {
      await h.tearDown();
      h = ResultsDashboardHarness()..setUp(dashboard: cplDashboard);
      await h.pump(tester, size: const Size(1440, 4000), query: view);
      expect(tester.takeException(), isNull);
      expect(find.textContaining('étape'), findsWidgets);
      expect(
        // « 5ème période » vient des données d'essai du remplissage et de la
        // clôture, qui sont celles d'une école en périodes.
        find.textContaining(
          RegExp('(?<!5e |5ème )période', caseSensitive: false),
        ),
        findsNothing,
      );
    });
  }

  testWidgets('rythme mixte : une frise par rythme, l’année seule', (
    tester,
  ) async {
    await h.tearDown();
    h = ResultsDashboardHarness()..setUp(dashboard: mixedDashboard);
    await h.pump(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Primaire'), findsWidgets);
    expect(find.text('Secondaire'), findsWidgets);
  });

  testWidgets('la question de l’adresse est posée à l’ouverture', (
    tester,
  ) async {
    await h.pump(
      tester,
      query:
          'cible=TRIMESTER:SOUS_PERIODE:3&perimetre=niveau'
          '&id=22222222-2222-2222-2222-222222222222',
    );
    verify(
      () => h.repository.dashboard(
        'ay-1',
        const ResultsQuestion(
          cibleKey: 'TRIMESTER:SOUS_PERIODE:3',
          scope: ResultsScope.level,
          scopeId: '22222222-2222-2222-2222-222222222222',
        ),
      ),
    ).called(1);
  });

  testWidgets('toucher une case de la frise écrit la cible dans l’adresse', (
    tester,
  ) async {
    await h.pump(tester);
    await tester.tap(find.text('P3').first);
    await tester.pumpAndSettle();
    expect(h.address['cible'], 'TRIMESTER:SOUS_PERIODE:3');
  });

  testWidgets('un 403 ne propose jamais « Réessayer »', (tester) async {
    when(
      () => h.repository.dashboard(any(), any()),
    ).thenAnswer((_) async => const Left(UnauthorizedFailure()));
    await h.pump(tester);
    expect(find.text('Accès réservé'), findsOneWidget);
    expect(find.text('Contacter l\'administrateur'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets('« Élèves sous 50 % » ouvre sa liste sur la même question', (
    tester,
  ) async {
    await h.pump(
      tester,
      size: const Size(1440, 3200),
      query: 'vue=statistiques',
    );
    await tester.tap(find.text('Voir la liste').first);
    await tester.pumpAndSettle();
    expect(find.text('KABONGO Ilunga Marie'), findsOneWidget);
    verify(
      () => h.repository.students(
        any(),
        any(),
        ResultsStudentFilter.belowThreshold,
        page: 0,
        size: any(named: 'size'),
      ),
    ).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('au premier chargement, le bandeau prend toute la largeur', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ResultsDashboardSkeleton()),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(KubaBanner)).width,
      tester.getSize(find.byType(ResultsDashboardSkeleton)).width,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('à l’école, la carte demande elle-même les cours faibles', (
    tester,
  ) async {
    await h.pump(
      tester,
      size: const Size(1440, 3200),
      query: 'vue=statistiques',
    );
    await tester.pumpAndSettle();
    // Un cours sans moyenne n'a rien à dire.
    expect(find.text('Latin 41 % · Chimie 48 %'), findsOneWidget);
  });

  testWidgets('Palmarès ouvre sa page sur la même période (I12)', (
    tester,
  ) async {
    await h.pump(tester);
    await tester.tap(find.text('Palmarès').first);
    await tester.pumpAndSettle();
    expect(h.path, endsWith(MenuConstants.resultatsPalmaresId));
    expect(h.address['cible'], isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clôturer demande la case « quand même » d’abord', (
    tester,
  ) async {
    await h.pump(tester, size: const Size(1440, 4000), query: 'vue=cloture');
    expect(find.text('Clôturer la 5e période'), findsOneWidget);
    await tester.tap(find.widgetWithText(ResultsBoardButton, 'Clôturer P5'));
    await tester.pumpAndSettle();
    ResultsBoardButton confirm() => tester.widget(
      find.widgetWithText(ResultsBoardButton, 'Clôturer P5').last,
    );
    expect(confirm().onPressed, isNull);
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(confirm().onPressed, isNotNull);
  });

  testWidgets('rouvrir exige un motif', (tester) async {
    await h.pump(tester, size: const Size(1440, 4000), query: 'vue=cloture');
    await tester.tap(find.text('Rouvrir P4').last);
    await tester.pumpAndSettle();
    ResultsBoardButton confirm() =>
        tester.widget(find.widgetWithText(ResultsBoardButton, 'Rouvrir P4'));
    expect(confirm().onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Erreur de saisie en 6e B');
    await tester.pump();
    expect(confirm().onPressed, isNotNull);
  });

  testWidgets('un examen manquant se déclare « sans examen »', (tester) async {
    final json = (resultsJson('closure')! as Map).cast<String, Object?>();
    final line = ((json['lignes']! as List).first as Map)
        .cast<String, Object?>();
    when(() => h.repository.closureBoard(any())).thenAnswer(
      (_) async => Right(
        ResultsClosureWire.board({
          ...json,
          'lignes': [
            {
              ...line,
              'examensManquants': [
                {
                  'classroomId': 'c1',
                  'classe': '6e B',
                  'cours': [
                    {
                      'coursId': 'k1',
                      'libelle': 'Dessin',
                      'periodeScolaireId': 'p3',
                    },
                    {'coursId': 'k2', 'libelle': 'Religion'},
                  ],
                },
              ],
            },
          ],
        }),
      ),
    );
    const exam = ResultsMissingExam(
      coursId: 'k1',
      libelle: 'Dessin',
      periodeScolaireId: 'p3',
    );
    when(
      () => h.repository.declareWithoutExam(exam, motif: any(named: 'motif')),
    ).thenAnswer((_) async => const Right(unit));
    await h.pump(tester, size: const Size(1440, 4000), query: 'vue=cloture');
    expect(find.text('6e B : Religion'), findsOneWidget);
    // Sans période nommée par le serveur, rien à déclarer : un seul bouton.
    await tester.tap(find.text('Sans examen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Déclarer sans examen'));
    await tester.pumpAndSettle();
    verify(() => h.repository.declareWithoutExam(exam, motif: '')).called(1);
    // La préparation est relue.
    verify(() => h.repository.closureBoard(any())).called(greaterThan(1));
  });

  testWidgets('un « sans examen » s’annule', (tester) async {
    final json = (resultsJson('closure')! as Map).cast<String, Object?>();
    final line = ((json['lignes']! as List).first as Map)
        .cast<String, Object?>();
    when(() => h.repository.closureBoard(any())).thenAnswer(
      (_) async => Right(
        ResultsClosureWire.board({
          ...json,
          'lignes': [
            {
              ...line,
              'examensDispenses': [
                {
                  'classroomId': 'c1',
                  'classe': '6e B',
                  'cours': [
                    {
                      'coursId': 'k1',
                      'libelle': 'Dessin',
                      'periodeScolaireId': 'p3',
                    },
                  ],
                },
              ],
            },
          ],
        }),
      ),
    );
    const exam = ResultsMissingExam(
      coursId: 'k1',
      libelle: 'Dessin',
      periodeScolaireId: 'p3',
    );
    when(
      () => h.repository.restoreExam(exam),
    ).thenAnswer((_) async => const Right(unit));
    await h.pump(tester, size: const Size(1440, 4000), query: 'vue=cloture');
    expect(find.text('Cours déclarés sans examen'), findsOneWidget);
    await tester.tap(find.text('Remettre l’examen'));
    await tester.pumpAndSettle();
    expect(find.text('Remettre l’examen de Dessin'), findsOneWidget);
    await tester.tap(find.text('Remettre l’examen').last);
    await tester.pumpAndSettle();
    verify(() => h.repository.restoreExam(exam)).called(1);
    // La préparation est relue.
    verify(() => h.repository.closureBoard(any())).called(greaterThan(1));
  });
}
