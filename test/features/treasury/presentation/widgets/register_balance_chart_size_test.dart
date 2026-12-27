import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/register_balance_chart.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/treasury_balance_line.dart';

import '../../../../test_helpers/reference_formats.dart';
import '../../treasury_fixtures.dart';

void main() {
  /// La hauteur du tracé, et si les chiffres sont à côté du nom.
  Future<(double, bool)> measure(WidgetTester tester, double card) async {
    setTestWindow(tester, const Size(1280, 1000));
    await tester.pumpWidget(
      treasuryHost(
        Center(
          child: SizedBox(
            width: card,
            child: RegisterBalanceChart(
              series: treasuryEvolution().series.first,
              granularity: EvolutionGranularity.week,
              period: EvolutionPeriod.month,
            ),
          ),
        ),
      ),
    );
    final name = tester.getRect(find.text('Caisse USD'));
    final inflows = tester.getRect(find.text('Entrées'.toUpperCase()));
    return (
      tester.getSize(find.byType(TreasuryBalanceLine)).height,
      inflows.left > name.right && inflows.top < name.bottom + 20,
    );
  }

  testWidgets('la courbe suit la largeur reçue, comme la maquette', (
    tester,
  ) async {
    // Marges de carte de 18 : 290 au téléphone, 545 à 1280, 780 en 960.
    expect(await measure(tester, 290), (162, false));
    expect(await measure(tester, 545), (178, false));
    expect(await measure(tester, 780), (208, true));
  });
}
