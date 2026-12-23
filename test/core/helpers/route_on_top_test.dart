import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/helpers/route_on_top.dart';

void main() {
  testWidgets('navigateur imbriqué : une modale racine le dit', (t) async {
    late BuildContext page;
    await t.pumpWidget(
      MaterialApp(
        home: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (context) {
              page = context;
              return const Text('page');
            },
          ),
        ),
      ),
    );
    expect(isRouteOnTop(page), isTrue);

    showDialog<void>(context: page, builder: (_) => const Text('fenêtre'));
    await t.pumpAndSettle();
    // Le piège : la page se croit toujours au premier plan.
    expect(ModalRoute.of(page)!.isCurrent, isTrue);
    expect(isRouteOnTop(page), isFalse);

    Navigator.of(page, rootNavigator: true).pop();
    await t.pumpAndSettle();
    expect(isRouteOnTop(page), isTrue);
  });
}
