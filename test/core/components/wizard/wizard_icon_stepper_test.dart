import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/wizard/wizard_icon_stepper.dart';
import 'package:school_app_flutter/core/components/wizard/wizard_step_progression.dart';

void main() {
  final items = [
    for (final label in ['Un', 'Deux', 'Trois', 'Quatre'])
      WizardIconStepItem(
        label: label,
        icon: Icons.circle_outlined,
        tone: Colors.blue,
        hint: label == 'Deux' ? 'facultatif' : null,
        semanticsLabel: 'étape $label',
      ),
  ];

  Future<List<int>> pump(
    WidgetTester tester, {
    required bool compact,
    double width = 800,
  }) async {
    final taps = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: width,
            child: WizardIconStepper(
              items: items,
              compact: compact,
              // Étape 3 courante ; 4 jamais atteinte.
              progression: const WizardStepProgression(
                stepCount: 4,
                currentStep: 1,
                maxStep: 2,
              ),
              onStepTap: taps.add,
            ),
          ),
        ),
      ),
    );
    return taps;
  }

  testWidgets('on revient sur une étape atteinte, jamais au-delà', (t) async {
    final taps = await pump(t, compact: false);
    await t.tap(find.bySemanticsLabel('étape Un'));
    await t.tap(find.bySemanticsLabel('étape Trois'));
    await t.tap(find.bySemanticsLabel('étape Quatre'));
    await t.tap(find.bySemanticsLabel('étape Deux'));
    expect(taps, [0, 2]);
    expect(find.text('facultatif'), findsOneWidget);
  });

  testWidgets('compact : seul le libellé courant, cibles de 48', (t) async {
    await pump(t, compact: true, width: 360);
    expect(find.text('Deux'), findsOneWidget);
    expect(find.text('Un'), findsNothing);
    expect(find.text('facultatif'), findsNothing);
    final size = t.getSize(find.bySemanticsLabel('étape Un'));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(t.takeException(), isNull);
  });
}
