import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/chart_height.dart';
import 'package:school_app_flutter/core/components/charts/chart_label_density.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:school_app_flutter/core/components/charts/line_chart_point.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/helpers/number_formatter_helper.dart';

/// Graphique en ligne générique pour visualiser une évolution dans le temps.
///
/// [points] : données ordonnées (abscisse = index de la liste).
/// [lineColor] : couleur principale de la ligne.
/// [highlightColor] : couleur du point mis en évidence.
///
/// Par défaut le domaine vertical est dynamique (0 → max×1.2, grille /4 —
/// rendu historique). Pour un domaine FIXE (ex. un taux 70–100 %), fournir
/// [minY]/[maxY] (grille en 3 intervalles). [targetLine] ajoute une ligne
/// d'objectif horizontale pointillée et [leftLabelFormatter] personnalise les
/// libellés de l'axe Y (ex. suffixe « % »).
class EvolutionLineChart extends StatelessWidget {
  final List<LineChartPoint> points;
  final Color lineColor;
  final Color highlightColor;

  /// Bornes verticales fixes (optionnelles). Si nulles → domaine dynamique.
  final double? minY;
  final double? maxY;

  /// Ligne d'objectif horizontale pointillée (ex. 95). Nulle → aucune.
  final double? targetLine;
  final Color? targetLineColor;
  final String? targetLineLabel;

  /// Formateur des libellés de l'axe Y (défaut : entier via NumberFormatter).
  final String Function(double value)? leftLabelFormatter;

  /// L'infobulle d'un point, écrite par l'appelant (un montant avec sa
  /// devise, sa date). `null` — le défaut — : l'infobulle d'origine de
  /// fl_chart, la valeur brute.
  final String Function(int index)? tooltipLabel;

  /// Largeur réservée aux libellés de l'axe Y : 36 par défaut, davantage pour
  /// un montant (« 8,7 M FC »).
  final double leftAxisWidth;

  /// La courbe lissée ne descend pas sous un point bas pour en rejoindre un
  /// haut (un montant n'est jamais négatif). Faux — le défaut — : le lissage
  /// d'origine.
  final bool preventCurveOvershoot;

  const EvolutionLineChart({
    super.key,
    required this.points,
    required this.lineColor,
    required this.highlightColor,
    this.minY,
    this.maxY,
    this.targetLine,
    this.targetLineColor,
    this.targetLineLabel,
    this.leftLabelFormatter,
    this.tooltipLabel,
    this.leftAxisWidth = _defaultLeftAxisWidth,
    this.preventCurveOvershoot = false,
  });

  /// Points visibles à la progression [progress] : la courbe se trace de
  /// gauche à droite au lieu d'apparaître d'un bloc.
  ///
  /// La tête est interpolée entre les deux points qui l'encadrent, sinon le
  /// tracé avancerait par à-coups d'un point au suivant. Le domaine, lui, reste
  /// celui des données réelles : l'échelle ne bouge pas pendant le tracé, et la
  /// courbe garde sa forme définitive dès le premier pixel.
  List<FlSpot> _sweptSpots(double progress) {
    final head = (points.length - 1) * progress;
    final spots = <FlSpot>[
      for (int i = 0; i < points.length && i <= head; i++)
        FlSpot(i.toDouble(), points[i].value),
    ];
    final last = head.floor();
    if (last < points.length - 1 && head > last) {
      final ratio = head - last;
      final from = points[last].value;
      final to = points[last + 1].value;
      spots.add(FlSpot(head, from + (to - from) * ratio));
    }
    return spots;
  }

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();

    final dynamicMax = points
        .map((p) => p.value)
        .reduce((a, b) => a > b ? a : b);
    final bool hasFixedDomain = maxY != null;
    final double resolvedMinY = minY ?? 0;
    final double resolvedMaxY =
        maxY ?? (dynamicMax * 1.2).ceilToDouble().clamp(10.0, double.infinity);
    // Domaine fixe → 3 intervalles (ex. 70/80/90/100) ; sinon /4 (historique).
    final double gridInterval = hasFixedDomain
        ? ((resolvedMaxY - resolvedMinY) / 3).clamp(1.0, double.infinity)
        : (resolvedMaxY / 4).clamp(1.0, double.infinity);
    final Color targetColor = targetLineColor ?? AppColors.terreCuite;

    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: ChartHeight.forWidth(
          constraints.maxWidth,
          min: AppDimensions.enrollmentStatsChartSectionHeight,
        ),
        child: _chart(
          resolvedMinY: resolvedMinY,
          resolvedMaxY: resolvedMaxY,
          gridInterval: gridInterval,
          hasFixedDomain: hasFixedDomain,
          targetColor: targetColor,
          labelStep: chartLabelStep(
            count: points.length,
            width: constraints.maxWidth - leftAxisWidth,
            minSpacing: AppDimensions.chartAxisLabelMinSpacing,
          ),
        ),
      ),
    );
  }

  static const double _defaultLeftAxisWidth = 36;

  /// Une étiquette sur [step] ; le point mis en avant garde toujours la
  /// sienne, et ses voisins trop proches s'effacent devant lui.
  bool _showsLabel(int index, int step) {
    if (points[index].isHighlighted) return true;
    for (var i = 0; i < points.length; i++) {
      if (points[i].isHighlighted && (i - index).abs() < step) return false;
    }
    return index % step == 0;
  }

  /// L'infobulle : celle de l'appelant s'il en écrit une, sinon celle d'origine.
  LineTouchData _touch() {
    final label = tooltipLabel;
    if (label == null) return const LineTouchData();
    return LineTouchData(
      touchTooltipData: LineTouchTooltipData(
        getTooltipColor: (_) => AppColors.textPrimary,
        fitInsideHorizontally: true,
        fitInsideVertically: true,
        getTooltipItems: (spots) => [
          for (final spot in spots)
            LineTooltipItem(
              label(spot.x.round()),
              AppTextStyles.caption.copyWith(
                color: AppColors.surfaceRaised,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _chart({
    required double resolvedMinY,
    required double resolvedMaxY,
    required double gridInterval,
    required bool hasFixedDomain,
    required Color targetColor,
    required int labelStep,
  }) {
    return ChartEntrance(
      builder: (context, motion) => LineChart(
        LineChartData(
          minX: 0,
          maxX: (points.length - 1).toDouble(),
          minY: resolvedMinY,
          maxY: resolvedMaxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: gridInterval,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.enrollmentStatsChartGrid,
              strokeWidth: 1,
            ),
          ),
          extraLinesData: targetLine == null
              ? const ExtraLinesData()
              : ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: targetLine!,
                      color: targetColor,
                      strokeWidth: 1.3,
                      dashArray: const [5, 4],
                      label: targetLineLabel == null
                          ? HorizontalLineLabel()
                          : HorizontalLineLabel(
                              show: true,
                              alignment: Alignment.topRight,
                              style: AppTextStyles.caption.copyWith(
                                color: targetColor,
                                fontWeight: FontWeight.w600,
                              ),
                              labelResolver: (_) => targetLineLabel!,
                            ),
                    ),
                  ],
                ),
          lineTouchData: _touch(),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: leftAxisWidth,
                interval: hasFixedDomain ? gridInterval : null,
                getTitlesWidget: (value, meta) => Text(
                  (leftLabelFormatter ??
                      NumberFormatterHelper.formatYAxisLabel)(value),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontFeatures: AppTextStyles.tabularFigures,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                // Chaque point est visité : sans pas imposé, fl_chart filtre
                // de son côté, et les deux filtres se multipliaient (deux
                // étiquettes sur vingt points).
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= points.length) {
                    return const SizedBox.shrink();
                  }
                  if (!_showsLabel(idx, labelStep)) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    points[idx].label,
                    style: AppTextStyles.caption.copyWith(
                      color: points[idx].isHighlighted
                          ? highlightColor
                          : AppColors.textSecondary,
                      fontWeight: points[idx].isHighlighted
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: _sweptSpots(motion.progress),
              isCurved: true,
              preventCurveOverShooting: preventCurveOvershoot,
              color: lineColor,
              barWidth: 2.5,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                checkToShowDot: (spot, _) =>
                    points[spot.x.toInt()].isHighlighted,
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 5,
                  color: highlightColor,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    lineColor.withValues(alpha: 0.18),
                    lineColor.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
        duration: motion.duration,
        curve: motion.curve,
      ),
    );
  }
}
