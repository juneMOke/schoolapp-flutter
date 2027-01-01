import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/report_mini_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

void main() {
  Future<TestGesture> hoverBottomEdge(
    WidgetTester tester, {
    VoidCallback? onPressed,
    bool still = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: Center(
            child: ReportMiniButton(
              format: CashReportFormat.pdf,
              onPressed: onPressed,
            ),
          ),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(
      // Le bord bas du carré visible, dans la zone de 48.
      tester.getCenter(find.byType(ReportMiniButton)) +
          const Offset(0, AppDimensions.rowEyeSquare / 2 - 0.5),
    );
    await tester.pump();
    return mouse;
  }

  double top(WidgetTester tester) => tester.getTopLeft(find.byType(Icon)).dy;

  testWidgets('au survol, il monte de 2 px en 180 ms, puis redescend', (
    tester,
  ) async {
    final mouse = await hoverBottomEdge(tester, onPressed: () {});
    final rest = top(tester);
    await tester.pump(const Duration(milliseconds: 180));
    expect(rest - top(tester), moreOrLessEquals(2, epsilon: 0.01));
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(top(tester), moreOrLessEquals(rest, epsilon: 0.01));
  });

  testWidgets('la souris sur son bord bas : il reste levé', (tester) async {
    await hoverBottomEdge(tester, onPressed: () {});
    final rest = top(tester);
    await tester.pump(const Duration(milliseconds: 180));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(rest - top(tester), moreOrLessEquals(2, epsilon: 0.01));
    }
  });

  for (final (name, onPressed, still) in [
    ('hors ligne', null, false),
    ('mouvement réduit', () {}, true),
  ]) {
    testWidgets('$name : il ne bouge pas', (tester) async {
      await hoverBottomEdge(tester, onPressed: onPressed, still: still);
      final rest = top(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expect(top(tester), rest);
    });
  }
}
