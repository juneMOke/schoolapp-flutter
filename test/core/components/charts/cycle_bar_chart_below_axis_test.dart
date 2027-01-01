import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/charts/bar_chart_item.dart';
import 'package:school_app_flutter/core/components/charts/cycle_bar_chart.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

void main() {
  const items = [
    BarChartItem(
      label: 'lun',
      value: 40,
      color: AppColors.enrollmentStatsAccent,
      below: 10,
      belowColor: AppColors.error,
    ),
    BarChartItem(
      label: 'mar',
      value: 20,
      color: AppColors.enrollmentStatsAccent,
    ),
  ];

  Future<BarChartData> pump(WidgetTester tester, {bool below = false}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 600,
            child: CycleBarChart(items: items, showBelowAxis: below),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return tester.widget<BarChart>(find.byType(BarChart)).data;
  }

  testWidgets('sans l option, rien ne passe sous l axe (rendu inchange)', (
    tester,
  ) async {
    final data = await pump(tester);
    for (final group in data.barGroups) {
      for (final rod in group.barRods) {
        expect(rod.fromY, greaterThanOrEqualTo(0));
        expect(rod.rodStackItems, isEmpty);
      }
    }
    // L'axe garde son bas calculé par fl_chart (0 pour des valeurs positives).
    expect(data.minY == 0 || data.minY.isNaN, isTrue);
  });

  testWidgets('avec l option, la part retiree descend sous l axe en rouge', (
    tester,
  ) async {
    final data = await pump(tester, below: true);
    expect(data.minY, lessThan(0));
    final first = data.barGroups.first.barRods.single;
    expect(first.fromY, -10);
    expect(first.toY, 40);
    expect(first.rodStackItems.first.color, AppColors.error);
    expect(first.rodStackItems.first.toY, 0);
    // Une barre sans retrait reste posee sur l axe.
    final second = data.barGroups.last.barRods.single;
    expect(second.fromY, 0);
    expect(second.rodStackItems, isEmpty);
  });

  testWidgets('une annulation bien plus forte que les recettes ne hachure pas '
      'le trace', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 600,
            child: CycleBarChart(
              showBelowAxis: true,
              items: [
                BarChartItem(
                  label: 'lun',
                  value: 10000,
                  color: AppColors.enrollmentStatsAccent,
                  below: 200000,
                  belowColor: AppColors.error,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final data = tester.widget<BarChart>(find.byType(BarChart)).data;
    final lines = (data.maxY - data.minY) / data.gridData.horizontalInterval!;
    expect(lines, lessThanOrEqualTo(10));
  });

  testWidgets('une forte annulation laisse au montant sa place au sommet', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 600,
            child: CycleBarChart(
              items: [
                BarChartItem(
                  label: 'lun',
                  value: 46,
                  color: AppColors.enrollmentStatsAccent,
                  below: 900,
                  belowColor: AppColors.error,
                ),
              ],
              showBelowAxis: true,
              showValueLabels: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final finder = find.byType(BarChart);
    final data = tester.widget<BarChart>(finder).data;
    final plot =
        tester.getSize(finder).height -
        AppDimensions.enrollmentStatsChartBottomTitleHeight;
    final free = (data.maxY - 46) / (data.maxY - data.minY) * plot;
    expect(free, greaterThanOrEqualTo(AppDimensions.chartBarLabelHeight - 0.5));
  });
}
