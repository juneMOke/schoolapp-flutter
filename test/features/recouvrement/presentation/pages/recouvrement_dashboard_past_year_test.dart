import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_history.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_question.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/v2/perimeter/recovery_year_choice.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/v2/simulation/recovery_simulation_panel.dart';

import 'recouvrement_dashboard_page_harness.dart';

/// Recouvrement v3, § 4 : relire une année passée — version limitée,
/// établissement entier, sans fiches ni relances ni simulation.
void main() {
  late DashboardHarness h;

  setUpAll(DashboardHarness.registerFallbacks);

  setUp(() {
    h = DashboardHarness()..setUp();
    when(() => h.pastYears.pastAcademicYears('ay-1')).thenAnswer(
      (_) async => const [RecoveryPastYear(id: 'ay-0', name: '2025-2026')],
    );
  });

  tearDown(() => h.tearDown());

  testWidgets('sans année passée connue, pas de choix d\'année', (
    tester,
  ) async {
    when(
      () => h.pastYears.pastAcademicYears(any()),
    ).thenAnswer((_) async => []);
    await h.pump(tester);
    expect(find.byType(RecoveryYearChoice), findsNothing);
  });

  testWidgets('l\'adresse rouvre une année passée : établissement entier, '
      'version limitée', (tester) async {
    await h.pump(tester, query: 'frais=TUITION&perimetre=classe:c1&annee=ay-0');

    final asked = verify(
      () => h.repository.dashboard(
        captureAny(),
        captureAny(),
        pendingWrites: any(named: 'pendingWrites'),
        classOrder: any(named: 'classOrder'),
        criticalBelowPercent: any(named: 'criticalBelowPercent'),
      ),
    ).captured;
    expect(asked[0], 'ay-0');
    expect((asked[1] as RecoveryQuestion).scope, RecoveryScopeKind.school);
    expect(h.address['annee'], 'ay-0');
    expect(h.address['perimetre'], isNull);
    expect(find.byType(RecoveryPastYearNote), findsOneWidget);
    expect(find.byType(RecoverySimulationPanel), findsNothing);
    expect(find.text('Relancer ces familles'), findsNothing);
  });

  testWidgets('une année inconnue de l\'appareil retombe sur l\'année en '
      'cours', (tester) async {
    await h.pump(tester, query: 'frais=TUITION&annee=ay-autre');

    expect(h.askedYears(), ['ay-1']);
    expect(h.address['annee'], isNull);
    expect(find.byType(RecoveryPastYearNote), findsNothing);
    expect(find.byType(RecoverySimulationPanel), findsOneWidget);
  });

  for (final width in [360.0, 1440.0]) {
    testWidgets('année passée à $width dp, texte ×1,3 : rendu sans exception', (
      tester,
    ) async {
      await h.pump(
        tester,
        query: 'frais=TUITION&annee=ay-0',
        size: Size(width, 1600),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(RecoveryYearChoice), findsOneWidget);
    });
  }
}
