import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les couleurs des séries, dans l'ordre du serveur (principale d'abord).
const _seriesColors = [
  AppColors.bleuProfond,
  AppColors.terreCuite,
  AppColors.vertSavane,
  AppColors.rtbPlum,
];

Color resultsSeriesColor(int i) => _seriesColors[i % _seriesColors.length];

/// Les données fl_chart de la courbe des moyennes : une ligne pleine par
/// série, prolongée en pointillés jusqu'à la période en cours ; le seuil ;
/// la bande or des périodes choisies ; la bulle sombre au toucher.
class ResultsEvolutionData {
  /// L'air de part et d'autre de la première et de la dernière période.
  static const _axisMargin = 0.3;

  /// La demi-largeur de la bande or d'une période choisie.
  static const _bandHalfWidth = 0.4;

  final AppLocalizations l10n;
  final List<ResultsEvolutionSeries> series;
  final List<String> codes;
  final Set<int> hidden;
  final int seuil;
  final Set<String> selectedCodes;

  const ResultsEvolutionData({
    required this.l10n,
    required this.series,
    required this.codes,
    required this.hidden,
    required this.seuil,
    required this.selectedCodes,
  });

  LineChartData build(ChartMotion motion) {
    final bars = <LineChartBarData>[];
    final owners = <int>[];
    for (final (i, s) in series.indexed) {
      if (hidden.contains(i)) continue;
      final color = resultsSeriesColor(i);
      final width = s.principale
          ? AppDimensions.rtbChartLine
          : AppDimensions.rtbChartLineParent;
      final solid = <FlSpot>[];
      final dashed = <FlSpot>[];
      for (final (x, p) in s.points!.indexed) {
        final y = p.moyenne;
        final spot = y == null
            ? FlSpot.nullSpot
            : FlSpot(x.toDouble(), motion.lerpValue(y));
        if (p.enCours) {
          if (dashed.isEmpty &&
              solid.isNotEmpty &&
              solid.last != FlSpot.nullSpot) {
            dashed.add(solid.last);
          }
          dashed.add(spot);
        } else {
          solid.add(spot);
        }
      }
      LineChartBarData bar(List<FlSpot> spots, {bool dash = false}) =>
          LineChartBarData(
            spots: spots,
            color: color,
            barWidth: width,
            isCurved: false,
            dashArray: dash
                ? const [
                    AppDimensions.rtbChartDash ~/ 1,
                    AppDimensions.rtbChartDash ~/ 1,
                  ]
                : null,
            dotData: FlDotData(
              getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                radius: AppDimensions.rtbChartDot,
                color: AppColors.surfaceRaised,
                strokeColor: color,
                strokeWidth: width,
              ),
            ),
            belowBarData: s.principale && !dash
                ? BarAreaData(
                    show: true,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.rtbAreaTop, AppColors.rtbAreaBottom],
                    ),
                  )
                : BarAreaData(),
          );
      if (solid.isNotEmpty) {
        bars.add(bar(solid));
        owners.add(i);
      }
      if (dashed.length > 1) {
        bars.add(bar(dashed, dash: true));
        owners.add(i);
      }
    }
    // fl_chart ne peint plus rien, seuil compris, sans aucune ligne : une
    // ligne invisible garde l'axe et le seuil quand toutes sont masquées.
    if (bars.isEmpty) {
      bars.add(LineChartBarData(show: false, spots: const [FlSpot(0, 0)]));
      owners.add(0);
    }
    final selected = [
      for (final (x, code) in codes.indexed)
        if (selectedCodes.contains(code)) x,
    ];
    final minX = -_axisMargin;
    final maxX = codes.length - 1 + _axisMargin;
    return LineChartData(
      minX: minX,
      maxX: maxX,
      minY: AppDimensions.rtbChartMin,
      maxY: AppDimensions.rtbChartMax,
      lineBarsData: bars,
      rangeAnnotations: RangeAnnotations(
        verticalRangeAnnotations: [
          for (final x in selected)
            // fl_chart ne rogne pas les bandes : bornées à l'axe, sinon celle
            // de la première période déborde sur les graduations.
            VerticalRangeAnnotation(
              x1: (x - _bandHalfWidth).clamp(minX, maxX),
              x2: (x + _bandHalfWidth).clamp(minX, maxX),
              color: AppColors.rtbSelectionBand,
            ),
        ],
      ),
      extraLinesData: ExtraLinesData(
        horizontalLines: [
          HorizontalLine(
            y: seuil.toDouble(),
            color: AppColors.rtbDownInk,
            strokeWidth: AppDimensions.rtbRankMarker,
            dashArray: const [
              AppDimensions.rtbChartDash ~/ 1,
              AppDimensions.rtbChartDash ~/ 1,
            ],
          ),
        ],
      ),
      gridData: FlGridData(
        drawVerticalLine: false,
        horizontalInterval: 25,
        getDrawingHorizontalLine: (_) =>
            const FlLine(color: AppColors.border, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 25,
            reservedSize: AppDimensions.rtbChartAxis,
            getTitlesWidget: (v, meta) => SideTitleWidget(
              axisSide: meta.axisSide,
              child: Text(
                '${v.round()}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            reservedSize: AppDimensions.rtbChartAxis,
            getTitlesWidget: (v, meta) {
              final x = v.round();
              if (x != v || x < 0 || x >= codes.length) {
                return const SizedBox.shrink();
              }
              final on = selectedCodes.contains(codes[x]);
              return SideTitleWidget(
                axisSide: meta.axisSide,
                child: Text(
                  codes[x],
                  style: AppTextStyles.caption.copyWith(
                    color: on ? AppColors.rtbGoldInk : AppColors.textSecondary,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => AppColors.bleuProfond,
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipItems: (spots) {
            // À la jonction plein / pointillé, une série a deux points au
            // même endroit : une seule ligne dans la bulle.
            final seen = <int>{};
            return [
              for (final spot in spots)
                seen.add(owners[spot.barIndex])
                    ? _tooltip(
                        series,
                        owners[spot.barIndex],
                        spot,
                        codes,
                        seen.length == 1,
                      )
                    : null,
            ];
          },
        ),
      ),
    );
  }

  LineTooltipItem? _tooltip(
    List<ResultsEvolutionSeries> series,
    int owner,
    LineBarSpot spot,
    List<String> codes,
    bool first,
  ) {
    final s = series[owner];
    final x = spot.x.round();
    final point = x < s.points!.length ? s.points![x] : null;
    final value = point?.moyenne;
    final line = l10n.rtbTooltipLine(s.libelle, ResultsFormat.whole(value));
    return LineTooltipItem(
      first ? '${codes[x]}\n' : '',
      AppTextStyles.caption.copyWith(
        color: AppColors.rtbTooltipTitle,
        fontWeight: FontWeight.w700,
      ),
      textAlign: TextAlign.start,
      children: [
        TextSpan(
          text: line,
          style: AppTextStyles.caption.copyWith(color: AppColors.textOnDark),
        ),
      ],
    );
  }
}
