import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_scroll_target.dart';

import '../../treasury_fixtures.dart';

void main() {
  testWidgets('la cible vient à l’écran, une seule fois', (tester) async {
    var active = false;
    var reached = 0;
    late StateSetter update;
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      treasuryHost(
        SizedBox(
          height: 300,
          child: StatefulBuilder(
            builder: (_, setState) {
              update = setState;
              return SingleChildScrollView(
                controller: scroll,
                child: Column(
                  children: [
                    const SizedBox(height: 900),
                    TreasuryScrollTarget(
                      active: active,
                      onReached: () => reached++,
                      child: const SizedBox(height: 100, child: Text('cible')),
                    ),
                    const SizedBox(height: 900),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    expect(scroll.offset, 0);

    update(() => active = true);
    await tester.pumpAndSettle();
    expect(scroll.offset, 900);
    expect(reached, 1);

    // Une reconstruction ne ramène pas l'écran sur la cible.
    scroll.jumpTo(0);
    update(() {});
    await tester.pumpAndSettle();
    expect(scroll.offset, 0);
    expect(reached, 1);
  });
}
