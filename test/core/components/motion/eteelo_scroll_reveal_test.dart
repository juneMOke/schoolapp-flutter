import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_scroll_reveal.dart';

/// Combien de fois l'enfant a été monté : il l'est une fois de plus quand il
/// apparaît (ses animations repartent alors de zéro, sous les yeux).
class _Probe extends StatefulWidget {
  final String label;
  final List<String> mounts;
  const _Probe(this.label, this.mounts);

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    widget.mounts.add(widget.label);
  }

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 400, child: Text(widget.label));
}

Widget _page(List<String> mounts, {bool reduce = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(size: const Size(800, 600), disableAnimations: reduce),
    child: Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            for (var i = 0; i < 4; i++)
              EteeloScrollReveal(index: i, child: _Probe('p$i', mounts)),
          ],
        ),
      ),
    ),
  ),
);

double _opacityOf(WidgetTester tester, String label) {
  final opacities = tester.widgetList<Opacity>(
    find.ancestor(of: find.text(label), matching: find.byType(Opacity)),
  );
  return opacities.fold(1.0, (o, w) => o * w.opacity);
}

/// L'entrée part d'une minuterie, pas d'une image : `pumpAndSettle` seul
/// s'arrêterait avant elle.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('à l’écran : entrée en cascade, l’enfant remonté une fois', (
    tester,
  ) async {
    final mounts = <String>[];
    await tester.pumpWidget(_page(mounts));
    expect(_opacityOf(tester, 'p0'), 0);
    await _settle(tester);
    expect(_opacityOf(tester, 'p0'), 1);
    expect(_opacityOf(tester, 'p1'), 1);
    // p0 et p1 sont à l'écran (600 dp) : montés puis remontés en apparaissant.
    expect(mounts.where((m) => m == 'p0'), hasLength(2));
  });

  testWidgets('sous le pli : caché jusqu’à ce qu’on y défile', (tester) async {
    final mounts = <String>[];
    await tester.pumpWidget(_page(mounts));
    await _settle(tester);
    expect(_opacityOf(tester, 'p3'), 0);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -900),
    );
    await _settle(tester);
    expect(_opacityOf(tester, 'p3'), 1);
  });

  testWidgets('réduire les animations : tout est là, rien n’est remonté', (
    tester,
  ) async {
    final mounts = <String>[];
    await tester.pumpWidget(_page(mounts, reduce: true));
    expect(_opacityOf(tester, 'p3'), 1);
    await _settle(tester);
    expect(mounts, ['p0', 'p1', 'p2', 'p3']);
  });
}
