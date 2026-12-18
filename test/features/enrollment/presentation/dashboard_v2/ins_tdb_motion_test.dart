import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_arrow.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_session.dart';

/// Le mouvement du tableau de bord Inscriptions (spec v2.1 §6.2, A13-A15).
void main() {
  Widget app(Widget child, {DashboardMotion? motion, bool reduced = false}) {
    final body = motion == null
        ? child
        : DashboardMotionScope(motion: motion, child: child);
    return MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Scaffold(body: Center(child: body)),
      ),
    );
  }

  Widget count() => ResultsCount(
    value: 468,
    format: (v) => v.round().toString(),
    style: const TextStyle(),
  );

  test('sans scope, le tempo d’avant ; v2.1 pose l’ensemble en ≈ 2 s', () {
    expect(DashboardMotion.standard.count, AppMotion.entranceSlow);
    expect(DashboardMotion.v21.count, AppMotion.dashFigure);
    expect(DashboardMotion.v21.ring, AppMotion.dashTrace);
    expect(DashboardMotion.v21.panelLead, AppMotion.dashPanelLead);
  });

  testWidgets('un chiffre défile en 900 ms et finit à sa valeur (M1, A14)', (
    tester,
  ) async {
    await tester.pumpWidget(app(count(), motion: DashboardMotion.v21));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('468'), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('468'), findsOneWidget);
  });

  testWidgets('le lecteur d’écran ne lit que la valeur finale (A14)', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(count(), motion: DashboardMotion.v21));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.bySemanticsLabel('468'), findsOneWidget);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  testWidgets('retour dans la session : chiffres posés d’emblée (Q12)', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(count(), motion: DashboardMotion.v21.copyWith(figuresMove: false)),
    );
    expect(find.text('468'), findsOneWidget);
  });

  test(
    'les chiffres défilent au premier affichage de la session seulement',
    () {
      InsTdbSession.reset();
      expect(InsTdbSession.firstShow(), isTrue);
      expect(InsTdbSession.firstShow(), isFalse);
      InsTdbSession.reset();
    },
  );

  group('dépliage (M3)', () {
    Widget panel(bool open, {bool reduced = false}) => app(
      EteeloDisclosure(
        open: open,
        child: const SizedBox(height: 100, child: Text('motifs')),
      ),
      reduced: reduced,
    );

    testWidgets('s’ouvre et se referme en 400 ms', (tester) async {
      await tester.pumpWidget(panel(false));
      expect(find.text('motifs'), findsNothing);

      await tester.pumpWidget(panel(true));
      await tester.pump(AppMotion.disclose ~/ 2);
      final half = tester.getSize(find.byType(EteeloDisclosure)).height;
      expect(half, greaterThan(0));
      expect(half, lessThan(100));
      await tester.pump(AppMotion.disclose);
      expect(tester.getSize(find.byType(EteeloDisclosure)).height, 100);

      // Fermé : le contenu reste le temps de se replier.
      await tester.pumpWidget(panel(false));
      await tester.pump(AppMotion.disclose ~/ 2);
      expect(find.text('motifs'), findsOneWidget);
      await tester.pump(AppMotion.disclose);
      expect(find.text('motifs'), findsNothing);
    });

    testWidgets('mouvement réduit : ouvert aussitôt (A15)', (tester) async {
      await tester.pumpWidget(panel(false, reduced: true));
      await tester.pumpWidget(panel(true, reduced: true));
      await tester.pump();
      expect(tester.getSize(find.byType(EteeloDisclosure)).height, 100);
    });
  });

  testWidgets('sans souris, la flèche d’une ligne reste visible (Q10)', (
    tester,
  ) async {
    await tester.pumpWidget(app(const EteeloRowArrow(hovered: false)));
    final fade = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
    expect(fade.opacity, 1);
  });
}
