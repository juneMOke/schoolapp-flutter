import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';

import '../../test_helpers/reference_formats.dart';

/// Libellé en vrai gras, distinct de la valeur ; un cran plus grand sur poste.
void main() {
  Future<void> pump(WidgetTester tester, Size size) async {
    setTestWindow(tester, size);
    final controller = TextEditingController(text: 'BANZA');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EteeloTextInput(controller: controller, label: 'Nom'),
        ),
      ),
    );
  }

  TextStyle labelStyle(WidgetTester tester) =>
      tester.widget<Text>(find.text('Nom')).style!;

  TextStyle valueStyle(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).style!;

  testWidgets('téléphone : libellé gras 13, valeur normale 14', (tester) async {
    await pump(tester, const Size(360, 740));
    expect(labelStyle(tester).fontWeight, FontWeight.w700);
    expect(labelStyle(tester).fontSize, 13);
    expect(valueStyle(tester).fontWeight, FontWeight.w400);
    expect(valueStyle(tester).fontSize, 14);
  });

  testWidgets('poste : libellé gras 14, valeur 15', (tester) async {
    await pump(tester, const Size(1440, 900));
    expect(labelStyle(tester).fontWeight, FontWeight.w700);
    expect(labelStyle(tester).fontSize, 14);
    expect(valueStyle(tester).fontSize, 15);
  });
}
