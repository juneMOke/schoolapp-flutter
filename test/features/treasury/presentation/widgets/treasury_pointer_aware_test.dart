import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/device/pointer_kind_scope.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_date_picker.dart';

import '../../treasury_fixtures.dart';

/// Le sélecteur de date suit la main réelle (souris ou doigt), pas la
/// plateforme.
Future<void> _hover(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(5, 5));
  await mouse.moveTo(const Offset(8, 8));
  addTearDown(mouse.removePointer);
  await tester.pump();
}

void main() {
  group('sélecteur de date', () {
    Future<void> open(WidgetTester tester, {required bool mouse}) async {
      await tester.pumpWidget(
        treasuryHost(
          PointerKindScope(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => showTreasuryDatePicker(
                  context,
                  initialDate: DateTime(2026, 10, 22),
                  firstDate: DateTime(2026, 9, 1),
                  lastDate: DateTime(2026, 10, 22),
                ),
                child: const Text('ouvrir'),
              ),
            ),
          ),
        ),
      );
      if (mouse) await _hover(tester);
      await tester.tap(
        find.text('ouvrir'),
        kind: mouse ? PointerDeviceKind.mouse : PointerDeviceKind.touch,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('au doigt : le calendrier', (tester) async {
      await open(tester, mouse: false);
      expect(find.byType(CalendarDatePicker), findsOneWidget);
      expect(find.byType(InputDatePickerFormField), findsNothing);
    });

    testWidgets('à la souris : la saisie', (tester) async {
      await open(tester, mouse: true);
      expect(find.byType(InputDatePickerFormField), findsOneWidget);
    });
  });
}
