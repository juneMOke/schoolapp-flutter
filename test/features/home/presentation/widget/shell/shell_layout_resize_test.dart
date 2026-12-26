import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_layout.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_navigation_provider.dart';

import '../../helpers/shell_harness.dart';

/// Une rotation franchit le seuil tiroir ↔ barre pendant qu'une bulle d'aide
/// est ouverte dans l'écran : elle vit dans l'`Overlay`, au-dessus de la
/// coquille, et Flutter refuse qu'on la déplace pendant la mise en page.
void main() {
  for (final (from, to) in const [
    (Size(740, 1000), Size(1440, 1000)),
    (Size(1440, 1000), Size(740, 1000)),
  ]) {
    testWidgets('bulle ouverte, ${from.width} → ${to.width}', (tester) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = from;
      await tester.pumpWidget(
        buildShellHarness(
          page: const ShellNavigationProvider(
            subMenuId: null,
            child: ShellLayout(
              screen: Center(
                child: Tooltip(message: 'Une aide', child: Text('écran')),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      tester
          .state<TooltipState>(
            find.ancestor(
              of: find.text('écran'),
              matching: find.byType(Tooltip),
            ),
          )
          .ensureTooltipVisible();
      await tester.pump(const Duration(milliseconds: 300));

      tester.view.physicalSize = to;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('écran'), findsOneWidget);
    });
  }
}
