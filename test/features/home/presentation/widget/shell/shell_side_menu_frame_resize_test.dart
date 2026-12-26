import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_navigation_provider.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_side_menu_frame.dart';

import '../../helpers/shell_harness.dart';

/// Le dossier d'un élève, le compte, l'encaissement : une rotation fait
/// paraître ou partir le menu pendant qu'une bulle est ouverte dans la page.
/// Même piège que la coquille (`shell_layout_resize_test.dart`).
void main() {
  for (final topBar in [false, true]) {
    for (final (from, to) in const [
      (Size(740, 1000), Size(1440, 1000)),
      (Size(1440, 1000), Size(740, 1000)),
      (Size(1000, 1000), Size(1440, 1000)),
    ]) {
      testWidgets('bulle ouverte, ${from.width} → ${to.width}, '
          'barre d en-tête : $topBar', (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = from;
        await tester.pumpWidget(
          buildShellHarness(
            page: ShellNavigationProvider(
              subMenuId: null,
              child: ShellSideMenuFrame(
                subMenuId: 'inscriptions',
                topBar: topBar,
                child: const Material(child: _Page()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'saisie');

        tester
            .state<TooltipState>(
              find.ancestor(
                of: find.text('page'),
                matching: find.byType(Tooltip),
              ),
            )
            .ensureTooltipVisible();
        await tester.pump(const Duration(milliseconds: 300));

        tester.view.physicalSize = to;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('page'), findsOneWidget);
        expect(find.text('saisie'), findsOneWidget);

        // La page lit toujours la largeur qu'elle occupe vraiment.
        final page = find.byType(_Page);
        expect(
          MediaQuery.sizeOf(tester.element(page)).width,
          tester.getSize(page).width,
        );
      });
    }
  }
}

class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      Tooltip(message: 'Une aide', child: Text('page')),
      TextField(),
    ],
  );
}
