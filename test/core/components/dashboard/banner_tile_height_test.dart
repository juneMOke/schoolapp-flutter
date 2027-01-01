import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';

void main() {
  testWidgets('un long montant ne rend pas la tuile plus haute qu\'un court', (
    tester,
  ) async {
    Future<double> heightOf(String unit) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 160,
                child: IntrinsicHeight(
                  child: BannerTile(
                    icon: Icons.payments_outlined,
                    label: 'Recettes',
                    accent: Colors.green,
                    semanticsLabel: 'Recettes',
                    detail: 'x',
                    values: [BannerTileValue(1, (v) => '$v $unit')],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(BannerTile)).height;
    }

    expect(await heightOf('500 000 000 FC'), await heightOf('FC'));
  });
}
