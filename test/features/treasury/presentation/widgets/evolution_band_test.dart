import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/evolution_range.dart';

import '../../treasury_fixtures.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    EvolutionPeriod period,
    DateTime from,
    DateTime to,
  ) => tester.pumpWidget(
    treasuryHost(
      EvolutionBand(
        today: demoDay,
        evolution: TreasuryEvolution(
          period: period,
          from: from,
          to: to,
          granularity: EvolutionGranularity.month,
          cashDays: 45,
          series: const [],
        ),
      ),
    ),
  );

  testWidgets('la plage s arrête à la journée en cours', (tester) async {
    await pump(
      tester,
      EvolutionPeriod.year,
      DateTime(2026, 9),
      DateTime(2027, 7, 2),
    );
    expect(find.textContaining('22 oct. 2026 · 45 jours'), findsOneWidget);
    expect(find.textContaining('2027'), findsNothing);
  });

  testWidgets('aujourd hui : le jour en entier, sans compte de jours', (
    tester,
  ) async {
    await pump(tester, EvolutionPeriod.today, demoDay, demoDay);
    expect(find.textContaining('jeudi 22 oct.'), findsOneWidget);
    expect(find.textContaining('de caisse'), findsNothing);
  });
}
