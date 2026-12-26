import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/shell_harness.dart';

/// Une info-bulle ouverte quand la fenêtre change de forme laissait toute
/// l'application sur un écran d'erreur.
void main() {
  for (final from in const [Size(740, 360), Size(360, 740)]) {
    testWidgets(
      'info-bulle ouverte, la coquille change de forme depuis $from',
      (t) async {
        addTearDown(t.view.reset);
        t.view.physicalSize = from;
        t.view.devicePixelRatio = 1;
        await t.pumpWidget(buildShellHarness());
        await t.pumpAndSettle();
        final tips = find.byType(Tooltip);
        final n = t.widgetList(tips).length;
        expect(n, greaterThan(0));
        final m = await t.createGesture(kind: PointerDeviceKind.mouse);
        await m.addPointer(location: Offset.zero);
        for (var i = 0; i < n; i++) {
          if (i >= t.widgetList(tips).length) break;
          await m.moveTo(t.getCenter(tips.at(i)));
          await t.pump(const Duration(seconds: 1));
          await t.pump(const Duration(seconds: 1));
          t.view.physicalSize = const Size(1440, 1100);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: 'aller $i');
          t.view.physicalSize = from;
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: 'retour $i');
        }
      },
    );
  }
}
