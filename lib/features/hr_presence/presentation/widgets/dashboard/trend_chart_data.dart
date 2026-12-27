import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/trend_chart.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que [TrendChart] donne à dessiner : axes, moyenne, info-bulle, courbes.
class TrendChartData {
  static const double _top = 100;

  final List<HrAttendanceWeek> weeks;

  /// Le bas de l'axe, et la moyenne de présence.
  final double floor;
  final int? mean;

  /// La phrase de chaque semaine, dans son info-bulle.
  final List<String> sentences;
  final AppLocalizations l10n;

  /// La place des étiquettes, et leur pas.
  final double axis;
  final double axisHeight;
  final int step;

  /// L'échelle du point d'une semaine pendant son éclosion.
  final double Function(int index) dotScale;

  const TrendChartData({
    required this.weeks,
    required this.floor,
    required this.mean,
    required this.sentences,
    required this.l10n,
    required this.axis,
    required this.axisHeight,
    required this.step,
    required this.dotScale,
  });

  LineChartData build() {
    // fl_chart cale ses graduations sur zéro : on trace au-dessus du bas.
    final half = (_top - floor) / 2;
    final mean = this.mean;
    final ink = AppTypography.labelSmall.copyWith(color: AppColors.textMutedAa);
    return LineChartData(
      minX: 0,
      maxX: math.max(1, weeks.length - 1).toDouble(),
      minY: 0,
      maxY: _top - floor,
      borderData: FlBorderData(
        border: const Border.symmetric(
          horizontal: BorderSide(color: AppColors.border),
        ),
      ),
      gridData: FlGridData(
        drawVerticalLine: false,
        horizontalInterval: half,
        getDrawingHorizontalLine: (_) =>
            const FlLine(color: AppColors.border, strokeWidth: 1),
      ),
      extraLinesData: ExtraLinesData(
        horizontalLines: [
          if (mean != null)
            HorizontalLine(
              y: mean - floor,
              color: AppColors.textMutedAa,
              strokeWidth: 1,
              dashArray: AppDimensions.hrPresDashTrendDash,
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.bottomLeft,
                style: ink.copyWith(
                  color: AppColors.presenceMarkPresentInk,
                  fontWeight: FontWeight.w600,
                ),
                labelResolver: (_) => l10n.hrPresDashTrendAverage(mean),
              ),
            ),
        ],
      ),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: axis,
            interval: half,
            getTitlesWidget: (value, _) => Padding(
              padding: const EdgeInsets.only(right: AppSpacing.tight),
              child: Text(
                l10n.presenceRateValue((value + floor).round()),
                textAlign: TextAlign.end,
                style: ink,
              ),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: axisHeight,
            interval: 1,
            getTitlesWidget: (value, _) {
              final index = value.toInt();
              // Compté depuis la dernière semaine, toujours étiquetée.
              final shown =
                  value == index &&
                  index < weeks.length &&
                  (weeks.length - 1 - index) % step == 0;
              return shown
                  ? Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text(
                        TrendChart.weekLabel(weeks[index]),
                        style: ink,
                      ),
                    )
                  : const SizedBox.shrink();
            },
          ),
        ),
      ),
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipColor: (_) => AppColors.bleuProfond,
          getTooltipItems: (touched) => [
            for (final (index, spot) in touched.indexed)
              index > 0
                  ? null
                  : LineTooltipItem(
                      sentences[spot.x.toInt()],
                      AppTypography.labelMedium.copyWith(
                        color: AppColors.surfaceRaised,
                      ),
                    ),
          ],
        ),
      ),
      lineBarsData: [
        _line([
          for (final week in weeks) week.presenceRatePct,
        ], HrPresenceDashLabels.onTime),
        _line([
          for (final week in weeks) week.punctualityPct,
        ], HrPresenceDashLabels.late),
      ],
    );
  }

  LineChartBarData _line(List<int?> rates, Color color) => LineChartBarData(
    spots: [
      for (final (index, rate) in rates.indexed)
        rate == null ? FlSpot.nullSpot : FlSpot(index.toDouble(), rate - floor),
    ],
    color: color,
    barWidth: AppDimensions.hrPresDashTrendStroke,
    isStrokeJoinRound: true,
    dotData: FlDotData(
      getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
        radius: AppDimensions.hrPresDashTrendDot * dotScale(spot.x.toInt()),
        color: color,
        strokeWidth: dotScale(spot.x.toInt()),
        strokeColor: AppColors.surfaceRaised,
      ),
    ),
  );
}
