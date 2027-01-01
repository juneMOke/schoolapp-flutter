import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/grid/equal_height_row.dart';

void main() {
  testWidgets('un enfant qui grandit seul fait grandir toute la rangée', (
    tester,
  ) async {
    final lines = ValueNotifier(1);
    addTearDown(lines.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: EqualHeightRow(
            flexes: const [1, 1],
            children: [
              // Le texte change sans que la rangée soit rebâtie.
              Column(
                children: [
                  const Text('titre'),
                  ValueListenableBuilder(
                    valueListenable: lines,
                    builder: (_, count, _) =>
                        Text(List.filled(count, 'ligne').join('\n')),
                  ),
                ],
              ),
              const ColoredBox(key: Key('voisin'), color: Colors.black),
            ],
          ),
        ),
      ),
    );
    final before = tester.getSize(find.byKey(const Key('voisin'))).height;

    lines.value = 4;
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(const Key('voisin'))).height,
      greaterThan(before),
    );
  });
}
