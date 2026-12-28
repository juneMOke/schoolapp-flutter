import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_preview_panel.dart';
import 'package:school_app_flutter/features/student_photo/presentation/widgets/photo_slot.dart';

import '../../assistant_harness.dart';

void main() {
  testWidgets('740 : la photo reste à gauche des champs', (tester) async {
    await AssistantHarness().pump(tester, window: const Size(740, 1180));
    final photo = tester.getRect(find.byType(PhotoSlot));
    final name = tester.getRect(find.byType(TextField).first);
    final surname = tester.getRect(find.byType(TextField).at(1));
    expect(photo.right, lessThan(name.left));
    expect(
      surname.left,
      greaterThan(name.right),
      reason: 'deux colonnes de champs',
    );
  });

  testWidgets('480 : la photo passe au-dessus des champs', (tester) async {
    await AssistantHarness().pump(tester, window: const Size(480, 1800));
    final photo = tester.getRect(find.byType(PhotoSlot));
    final name = tester.getRect(find.byType(TextField).first);
    expect(photo.bottom, lessThan(name.top));
  });

  testWidgets('mouvement réduit : l\'aperçu se déplie et suit la rotation '
      'sans erreur de rendu', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await AssistantHarness().pump(tester, window: const Size(740, 1180));
    await tester.tap(find.byIcon(Icons.expand_more_rounded).first);
    await tester.pump();
    for (final width in [480.0, 740.0]) {
      tester.view.physicalSize =
          Size(width, 1180) * tester.view.devicePixelRatio;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    }
    expect(find.byType(AssistantPreviewBanner), findsOneWidget);
  });
}
