import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';

Widget _host(Widget child, {bool reduce = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduce),
  child: Directionality(textDirection: TextDirection.ltr, child: child),
);

double _opacity(WidgetTester t) => t
    .widget<Opacity>(
      find.descendant(
        of: find.byType(AssistantRise),
        matching: find.byType(Opacity),
      ),
    )
    .opacity;

double _dx(WidgetTester t) => t
    .widget<Transform>(
      find
          .descendant(
            of: find.byType(AssistantShake),
            matching: find.byType(Transform),
          )
          .first,
    )
    .transform
    .getTranslation()
    .x;

void main() {
  testWidgets('M7 : le bloc monte après son délai, puis est en place', (
    t,
  ) async {
    await t.pumpWidget(
      _host(
        const AssistantRise(
          delay: AppMotion.reviewStagger,
          child: SizedBox(width: 10, height: 10),
        ),
      ),
    );
    expect(_opacity(t), 0);
    await t.pump(AppMotion.reviewStagger);
    await t.pump(AppMotion.blockRise);
    expect(_opacity(t), 1);
  });

  testWidgets('mouvement réduit : le bloc est en place d\'emblée', (t) async {
    await t.pumpWidget(
      _host(
        const AssistantRise(
          delay: AppMotion.doneActions,
          child: SizedBox(width: 10, height: 10),
        ),
        reduce: true,
      ),
    );
    expect(_opacity(t), 1);
  });

  testWidgets('M6 : le tremblement rejoue à chaque nouvel essai', (t) async {
    Widget shake(int attempt) => _host(
      AssistantShake(trigger: attempt, child: const SizedBox(width: 10)),
    );
    await t.pumpWidget(shake(1));
    await t.pump();
    await t.pump(AppMotion.pop ~/ 8);
    expect(_dx(t), isNot(0));
    await t.pumpAndSettle();
    expect(_dx(t), 0);
    await t.pumpWidget(shake(2));
    await t.pump(AppMotion.pop ~/ 8);
    expect(_dx(t), isNot(0));
    await t.pumpAndSettle();
  });

  testWidgets('M11 : l\'anneau passe deux fois puis s\'arrête', (t) async {
    await t.pumpWidget(
      _host(
        const AssistantPulseRing(
          color: Colors.green,
          delay: AppMotion.alertRingDelay,
          child: SizedBox(width: 10, height: 10),
        ),
      ),
    );
    await t.pump(AppMotion.alertRingDelay);
    await t.pump(AppMotion.alertRing ~/ 2);
    expect(t.binding.hasScheduledFrame, isTrue);
    // pumpAndSettle rend la main : l'anneau ne tourne pas en boucle.
    await t.pumpAndSettle();
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}
