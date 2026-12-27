import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Contraste WCAG de deux couleurs opaques.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  Future<void> pump(WidgetTester tester, SyncStatus status, bool iconOnly) =>
      tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            backgroundColor: AppColors.bleuArdoise,
            body: Center(
              child: SyncIndicator(
                status: status,
                iconOnly: iconOnly,
                onDark: true,
                onTap: () {},
              ),
            ),
          ),
        ),
      );

  Color pillFill(WidgetTester tester) {
    final boxes = tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(SyncIndicator),
        matching: find.byType(DecoratedBox),
      ),
    );
    return boxes
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .firstWhere((d) => d.borderRadius == BorderRadius.circular(999))
        .color!;
  }

  void expectReadable(WidgetTester tester, {required bool iconOnly}) {
    // Les deux bouts du dégradé de la barre du haut.
    for (final bar in [AppColors.bleuProfond, AppColors.bleuArdoise]) {
      final fond = Color.alphaBlend(pillFill(tester), bar);
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(_contrast(icon.color!, fond), greaterThanOrEqualTo(3));
      if (iconOnly) continue;
      final text = tester.widget<Text>(
        find.descendant(
          of: find.byType(SyncIndicator),
          matching: find.byType(Text),
        ),
      );
      expect(_contrast(text.style!.color!, fond), greaterThanOrEqualTo(4.5));
    }
  }

  for (final status in SyncStatus.values) {
    for (final iconOnly in [false, true]) {
      testWidgets('$status, icône seule $iconOnly : lisible sur la barre, '
          'au repos et au survol', (tester) async {
        await pump(tester, status, iconOnly);
        expectReadable(tester, iconOnly: iconOnly);
        final rest = pillFill(tester);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(find.byType(SyncIndicator)));
        await tester.pumpAndSettle();

        expect(pillFill(tester), isNot(rest), reason: 'le survol se voit');
        expectReadable(tester, iconOnly: iconOnly);
      });
    }
  }
}
