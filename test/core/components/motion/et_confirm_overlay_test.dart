import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Une page, une fenêtre par-dessus, et le tampon qui referme la fenêtre.
Future<NavigatorState> _open(WidgetTester tester) async {
  final key = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MaterialApp(navigatorKey: key, home: const Text('accueil')),
  );
  key.currentState!.push<void>(
    MaterialPageRoute(builder: (_) => const Text('page')),
  );
  await tester.pumpAndSettle();
  showDialog<void>(
    context: key.currentContext!,
    builder: (context) => Dialog(
      child: SizedBox(
        width: 300,
        height: 300,
        child: EtConfirmOverlay(
          label: 'Paiement encaissé',
          onDone: () => Navigator.of(context).pop(),
        ),
      ),
    ),
  );
  await tester.pump();
  return key.currentState!;
}

void main() {
  testWidgets('le tampon referme sa fenêtre, et elle seule', (tester) async {
    await _open(tester);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Paiement encaissé'), findsNothing);
    expect(find.text('page'), findsOneWidget);
  });

  testWidgets('fenêtre fermée pendant le tampon : la page reste', (
    tester,
  ) async {
    // La sortie de la fenêtre recouvre alors la fin du tampon : on avance
    // image par image, un saut d'horloge ne passerait jamais par là.
    const frame = Duration(milliseconds: 10);
    final total = AppMotion.confirm + AppMotion.confirmFade;
    for (var before = 0; before <= 200; before += 20) {
      final nav = await _open(tester);
      final wait = total.inMilliseconds - before;
      for (var ms = 0; ms < wait; ms += 10) {
        await tester.pump(frame);
      }
      if (find.byType(EtConfirmOverlay).evaluate().isNotEmpty) {
        nav.popUntil((r) => r is PageRoute);
      }
      await tester.pumpAndSettle(frame);
      expect(find.text('page'), findsOneWidget, reason: '$before ms avant');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
