import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/status/save_state_indicator.dart';

void main() {
  testWidgets('le point pulse en enregistrement, se fige ensuite', (t) async {
    Widget app(SaveState s) => MaterialApp(
      home: Scaffold(
        body: SaveStateIndicator(state: s, text: 'x'),
      ),
    );
    await t.pumpWidget(app(SaveState.saving));
    await t.pump(const Duration(milliseconds: 300));
    expect(t.hasRunningAnimations, isTrue);
    await t.pumpWidget(app(SaveState.saved));
    await t.pump();
    expect(t.hasRunningAnimations, isFalse);
    expect(find.bySemanticsLabel('x'), findsOneWidget);
  });

  testWidgets('mouvement réduit : aucune pulsation', (t) async {
    await t.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: SaveStateIndicator(state: SaveState.saving, text: 'x'),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 300));
    expect(t.hasRunningAnimations, isFalse);
  });
}
