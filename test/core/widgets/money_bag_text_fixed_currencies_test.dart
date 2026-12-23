import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/widgets/money_bag_text.dart';

Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  final bag = MoneyBag.of([Money.parse(2000, 'USD'), Money.parse(0, 'CDF')]);

  testWidgets('par défaut : rien ne change (une ligne par devise présente)', (
    tester,
  ) async {
    await pump(
      tester,
      MoneyBagText(bag: MoneyBag.from(Money.parse(2000, 'USD'))),
    );
    expect(find.text('20,00 \$'), findsOneWidget);
  });

  testWidgets(
    'devises fixées : dollars puis francs, « — FC » pour zéro, compact',
    (tester) async {
      await pump(
        tester,
        MoneyBagText(bag: bag, currencies: const ['USD', 'CDF'], compact: true),
      );
      expect(find.text('20 \$'), findsOneWidget);
      expect(find.text('— FC'), findsOneWidget);
    },
  );

  testWidgets('devise absente du sac : tiret aussi', (tester) async {
    await pump(
      tester,
      const MoneyBagText(bag: MoneyBag.empty, currencies: ['USD', 'CDF']),
    );
    expect(find.text('— \$'), findsOneWidget);
    expect(find.text('— FC'), findsOneWidget);
  });
}
