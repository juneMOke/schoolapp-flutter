import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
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

  testWidgets('CPL : la frise à plat tient au téléphone', (tester) async {
    await h.tearDown();
    h = ResultsDashboardHarness()..setUp(dashboard: cplDashboard);
    await h.pump(tester, size: const Size(360, 740), textScale: 1.3);
    expect(tester.takeException(), isNull);
    expect(find.text('E4'), findsWidgets);
  });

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
    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets('une tranche de l’histogramme ouvre ses élèves', (tester) async {
    await h.pump(
      tester,
      size: const Size(1440, 3200),
      query: 'vue=statistiques',
    );
    await tester.tap(find.text('40-49'));
    await tester.pumpAndSettle();
    expect(find.text('KABONGO Ilunga Marie'), findsOneWidget);
    expect(tester.takeException(), isNull);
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

  testWidgets('la clôture est montrée, avec la case « quand même »', (
    tester,
  ) async {
    await h.pump(tester, size: const Size(1440, 4000), query: 'vue=cloture');
    expect(find.text('Clôturer : 5e période'), findsOneWidget);
    await tester.tap(find.widgetWithText(EteeloButton, 'Clôturer P5').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Je clôture quand même'), findsOneWidget);
  });
}
