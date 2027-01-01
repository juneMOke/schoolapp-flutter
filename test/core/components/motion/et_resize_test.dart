import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/motion/et_resize.dart';

void main() {
  for (final reduced in [true, false]) {
    testWidgets('changer de largeur ne lève rien — réduit : $reduced', (
      tester,
    ) async {
      Widget at(double width, double height) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Center(
          child: SizedBox(
            width: width,
            child: EtResize(
              duration: const Duration(milliseconds: 200),
              child: SizedBox(height: height),
            ),
          ),
        ),
      );
      await tester.pumpWidget(at(400, 40));
      await tester.pumpWidget(at(200, 90));
      expect(tester.takeException(), isNull);
      if (!reduced) await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(EtResize)).height, 90);
      expect(
        find.byType(AnimatedSize),
        reduced ? findsNothing : findsOneWidget,
      );
    });
  }
}
