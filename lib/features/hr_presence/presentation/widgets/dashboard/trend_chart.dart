import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:school_app_flutter/core/components/charts/chart_label_density.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les deux courbes de la tendance et la moyenne de présence en pointillés.
/// Une semaine sans pointage laisse un trou : la relier inventerait un taux.
class TrendChart extends StatelessWidget {
  /// Le bas de l'axe tant qu'aucun taux ne passe dessous.
  static const int defaultFloor = 70;
  static const int _step = 10;
  static const double _top = 100;

  final List<HrAttendanceWeek> weeks;

  const TrendChart({super.key, required this.weeks});

  /// La moyenne des semaines, pesée par leurs jours-agent pointés.
  static int? average(List<HrAttendanceWeek> weeks) {
    var scored = 0;
    var sum = 0;
    for (final week in weeks) {
      final rate = week.presenceRatePct;
      if (rate == null) continue;
      scored += week.scored;
      sum += week.scored * rate;
    }
    return scored == 0 ? null : (sum / scored).round();
  }

  static int floorOf(List<HrAttendanceWeek> weeks) => weeks
      .expand((week) => [week.presenceRatePct, week.punctualityPct])
      .nonNulls
      .fold(
        defaultFloor,
        (floor, rate) => math.min(floor, rate ~/ _step * _step),
      );

  /// « 18/5 ».
  static String weekLabel(HrAttendanceWeek week) {
    final date = DateTime.tryParse(week.weekStart);
    return date == null ? week.weekStart : '${date.day}/${date.month}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dates = MaterialLocalizations.of(context);
    final sentences = [
      for (final week in weeks)
        l10n.hrPresDashTrendPoint(
          HrPresenceDashLabels.mediumDay(week.weekStart, dates),
          HrPresenceDashLabels.percent(week.presenceRatePct, l10n),
          HrPresenceDashLabels.percent(week.punctualityPct, l10n),
        ),
    ];
    final scaler = MediaQuery.textScalerOf(context);
    final axis = scaler.scale(AppDimensions.hrPresDashTrendAxis);
    return Semantics(
      label: sentences.join('\n'),
      excludeSemantics: true,
      child: SizedBox(
        height: AppDimensions.hrPresDashTrendHeight,
        child: LayoutBuilder(
          builder: (context, box) => ChartEntrance(
            builder: (context, motion) => ClipRect(
              clipper: _Reveal(motion.progress),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                child: LineChart(
                  _data(
                    l10n,
                    sentences,
                    axis: axis,
                    axisHeight: scaler.scale(
                      AppDimensions.hrPresDashTrendAxisHeight,
                    ),
                    step: chartLabelStep(
                      count: weeks.length,
                      width: box.maxWidth - axis,
                      minSpacing: AppDimensions.chartAxisLabelMinSpacing,
                    ),
                  ),
                  duration: motion.duration,
                  curve: motion.curve,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  LineChartData _data(
    AppLocalizations l10n,
    List<String> sentences, {
    required double axis,
    required double axisHeight,
    required int step,
  }) {
    final floor = floorOf(weeks).toDouble();
    // fl_chart cale ses graduations sur zéro : on trace au-dessus du bas.
    final half = (_top - floor) / 2;
    final mean = average(weeks);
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
                alignment: Alignment.bottomRight,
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
                      child: Text(weekLabel(weeks[index]), style: ink),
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
        _line(
          [for (final week in weeks) week.presenceRatePct],
          floor,
          HrPresenceDashLabels.onTime,
        ),
        _line(
          [for (final week in weeks) week.punctualityPct],
          floor,
          HrPresenceDashLabels.late,
        ),
      ],
    );
  }

  static LineChartBarData _line(List<int?> rates, double floor, Color color) =>
      LineChartBarData(
        spots: [
          for (final (index, rate) in rates.indexed)
            rate == null
                ? FlSpot.nullSpot
                : FlSpot(index.toDouble(), rate - floor),
        ],
        color: color,
        barWidth: AppDimensions.hrPresDashTrendStroke,
        isStrokeJoinRound: true,
        dotData: FlDotData(
          getDotPainter: (_, _, _, _) => FlDotCirclePainter(
            radius: AppDimensions.hrPresDashTrendDot,
            color: color,
            strokeWidth: 1,
            strokeColor: AppColors.surfaceRaised,
          ),
        ),
      );
}

/// Dévoile le tracé de gauche à droite. Les points des bords dépassent un
/// peu du cadre : le voile ne les coupe pas.
class _Reveal extends CustomClipper<Rect> {
  final double progress;

  const _Reveal(this.progress);

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    -AppSpacing.lg,
    -AppSpacing.lg,
    size.width * progress + AppSpacing.lg * progress,
    size.height + AppSpacing.lg,
  );

  @override
  bool shouldReclip(_Reveal old) => old.progress != progress;
}
