import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/published_notice.dart';

import '../../../../helpers/capture_bench.dart';

/// Après la publication (arbitrage 8) : le communiqué se propose, il ne part
/// jamais seul.
void main() {
  Future<void> pump(WidgetTester tester, {VoidCallback? onWrite}) =>
      CaptureBench.pump(
        tester,
        Scaffold(
          body: PublishedNotice(
            name: '8e CTEB B',
            onWrite: onWrite,
            onDismiss: () {},
          ),
        ),
        size: const Size(360, 740),
        textScale: 1.3,
      );

  testWidgets('« Emploi du temps publié », et un communiqué à écrire', (
    tester,
  ) async {
    var written = 0;
    await pump(tester, onWrite: () => written++);
    expect(find.text('Emploi du temps publié'), findsOneWidget);
    expect(written, 0);
    await tester.tap(find.byIcon(Icons.campaign_outlined));
    expect(written, 1);
  });

  testWidgets('sans le droit d’envoyer, le bouton n’y est pas', (tester) async {
    await pump(tester);
    expect(find.text('Emploi du temps publié'), findsOneWidget);
    expect(find.byIcon(Icons.campaign_outlined), findsNothing);
  });
}
