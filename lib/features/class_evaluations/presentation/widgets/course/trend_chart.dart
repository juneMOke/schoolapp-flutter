import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/chart_height.dart';
import 'package:school_app_flutter/core/components/charts/chart_label_density.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une suite de pourcentages sur la même échelle, et celle d'un élève
/// par-dessus. Toucher un point le choisit.
class TrendChart extends StatelessWidget {
  static const _leftAxis = 44.0;
  static const _bottomAxis = 28.0;
  static const _half = 50.0;

  final List<String> labels;
  final List<double?> classroom;

  /// La courbe de l'élève ; une évaluation sans note la laisse vide.
  final List<double?>? student;
  final int? selected;
  final ValueChanged<int> onSelected;
  final String semantics;

  const TrendChart({
    super.key,
    required this.labels,
    required this.classroom,
    required this.selected,
    required this.onSelected,
    required this.semantics,
    this.student,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: semantics,
    container: true,
    excludeSemantics: true,
    child: LayoutBuilder(
      builder: (context, box) {
        final left = MediaQuery.textScalerOf(context).scale(_leftAxis);
        final bottom = MediaQuery.textScalerOf(context).scale(_bottomAxis);
        final step = chartLabelStep(
          count: labels.length,
          width: box.maxWidth - left,
          minSpacing: AppDimensions.chartAxisLabelMinSpacing,
        );
        return SizedBox(
          height: ChartHeight.forWidth(
            box.maxWidth,
            min: AppDimensions.enrollmentStatsChartSectionHeight,
          ),
          child: LineChart(
            LineChartData(
              // Un point seul se pose au milieu.
              minX: labels.length == 1 ? -1 : 0,
              maxX: labels.length == 1 ? 1 : labels.length - 1,
              minY: 0,
              maxY: 100,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: 25,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: AppColors.border, strokeWidth: 1),
              ),
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  HorizontalLine(
                    y: _half,
                    color: AppColors.terreCuite,
                    strokeWidth: 1.3,
                    dashArray: const [5, 4],
                  ),
                ],
              ),
              titlesData: _titles(step, left, bottom),
              lineTouchData: LineTouchData(
                touchSpotThreshold: AppDimensions.minTouchTarget / 2,
                handleBuiltInTouches: false,
                touchCallback: (event, response) {
                  final spot = response?.lineBarSpots?.firstOrNull;
                  if (event is FlTapUpEvent && spot != null) {
                    onSelected(spot.x.round());
                  }
                },
              ),
              lineBarsData: [
                _bar(classroom, AppColors.bleuArdoise),
                if (student case final student?)
                  _bar(student, AppColors.terreCuite),
              ],
            ),
          ),
        );
      },
    ),
  );

  LineChartBarData _bar(List<double?> values, Color color) => LineChartBarData(
    color: color,
    barWidth: 2.5,
    spots: [
      for (final (i, v) in values.indexed)
        if (v != null) FlSpot(i.toDouble(), v),
    ],
    dotData: FlDotData(
      getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
        radius: spot.x.round() == selected ? 7 : 4,
        color: color,
        strokeWidth: 2,
        strokeColor: AppColors.surfaceRaised,
      ),
    ),
  );

  FlTitlesData _titles(int step, double left, double bottom) {
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    const none = AxisTitles(sideTitles: SideTitles(showTitles: false));
    return FlTitlesData(
      topTitles: none,
      rightTitles: none,
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: left,
          interval: 25,
          getTitlesWidget: (value, _) =>
              Text('${value.round()}\u00a0%', maxLines: 1, style: style),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: bottom,
          interval: 1,
          getTitlesWidget: (value, _) {
            final i = value.round();
            return i < 0 || i >= labels.length || i % step != 0
                ? const SizedBox.shrink()
                : Text(labels[i], style: style);
          },
        ),
      ),
    );
  }
}
