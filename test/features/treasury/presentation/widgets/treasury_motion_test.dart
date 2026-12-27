import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_motion.dart';

/// Les mouvements propres à la trésorerie : leur durée, et leur absence en
/// mouvement réduit.
void main() {
  Widget host(Widget child, {bool reduced = false}) => MaterialApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: Center(child: child),
      ),
    ),
  );

  Widget glow(bool lit) => TreasuryGlow(
    lit: lit,
    color: Colors.green,
    borderRadius: BorderRadius.zero,
    duration: AppMotion.treasuryCardGlow,
    child: const SizedBox.square(dimension: 40),
  );
  Widget pop(bool closed) =>
      TreasuryPop(trigger: closed, child: const SizedBox.square(dimension: 40));
  Widget amount(int cents) => TreasuryRollingAmount(
    cents: cents,
    currency: TreasuryCurrency.usd,
    style: const TextStyle(),
  );

  bool glows(WidgetTester tester) => tester
      .widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(TreasuryGlow),
          matching: find.byType(DecoratedBox),
        ),
      )
      .any(
        (box) =>
            (box.decoration as BoxDecoration).boxShadow?.isNotEmpty ?? false,
      );
  double scale(WidgetTester tester) => tester
      .widget<ScaleTransition>(
        find.descendant(
          of: find.byType(TreasuryPop),
          matching: find.byType(ScaleTransition),
        ),
      )
      .scale
      .value;

  testWidgets('la caisse clôturée luit 1,6 s, une fois', (tester) async {
    await tester.pumpWidget(host(glow(false)));
    expect(glows(tester), isFalse);
    await tester.pumpWidget(host(glow(true)));
    await tester.pump(const Duration(milliseconds: 800));
    expect(glows(tester), isTrue);
    await tester.pump(const Duration(milliseconds: 850));
    await tester.pump();
    expect(glows(tester), isFalse);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('la pastille surgit de 0,6 à 1 en 380 ms', (tester) async {
    await tester.pumpWidget(host(pop(false)));
    expect(scale(tester), 1);
    await tester.pumpWidget(host(pop(true)));
    await tester.pump();
    expect(scale(tester), closeTo(0.6, 0.01));
    await tester.pump(const Duration(milliseconds: 400));
    expect(scale(tester), 1);
  });

  testWidgets('le montant roule en 450 ms jusqu au montant exact', (
    tester,
  ) async {
    await tester.pumpWidget(host(amount(482000)));
    await tester.pumpAndSettle();
    await tester.pumpWidget(host(amount(490050)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('4 900,50'), findsNothing);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'4\s900,50')), findsOneWidget);
  });

  testWidgets('mouvement réduit : l état final, sans lueur ni rebond', (
    tester,
  ) async {
    Widget all(bool done) => host(
      Column(children: [glow(done), pop(done), amount(done ? 490050 : 482000)]),
      reduced: true,
    );
    await tester.pumpWidget(all(false));
    await tester.pumpWidget(all(true));
    await tester.pump();
    expect(glows(tester), isFalse);
    expect(scale(tester), 1);
    expect(find.textContaining(RegExp(r'4\s900,50')), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
