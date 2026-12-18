import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:school_app_flutter/core/components/charts/chart_height.dart';
import 'package:school_app_flutter/core/components/charts/chart_label_density.dart';
import 'package:school_app_flutter/core/components/charts/stacked_bar_line_geometry.dart';
import 'package:school_app_flutter/core/components/charts/stacked_bar_line_layout.dart';
import 'package:school_app_flutter/core/components/charts/stacked_bar_line_painter.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';

export 'stacked_bar_line_layout.dart' show StackedBarLineSlot;

/// Barres empilées, avec une courbe sur une échelle de droite.
///
/// Composé pour le rythme des inscriptions (TDB Inscriptions v2, bloc D) : les
/// nouveaux et les anciens de chaque tranche en barres, l'effectif de l'école
/// en fin de tranche en courbe. Aucun graphique du socle ne portait les deux :
/// `CycleBarChart` et `EvolutionLineChart` dessinent chacun le sien.
///
/// Ce que la maquette laissait se chevaucher est réglé ici, une fois :
/// - graduations rondes à gauche ([NiceAxis]) ;
/// - le nombre d'une barre s'écarte de la courbe ([placeValueLabel]) ;
/// - l'échelle de droite ne garde que ses deux bouts, et tait le premier s'il
///   chevauche le dernier ([showsFirstLineLabel]).
///
/// La tranche en cours ([currentIndex]) est en relief comme sur la capture :
/// barre plus foncée, trait et libellé terre cuite.
///
/// Au survol (poste) ou au toucher, une bulle donne [tooltipLines] de la
/// tranche. Le tracé n'est pas lisible au lecteur d'écran : [semanticsLabel]
/// le résume, et l'écran donne les chiffres ailleurs.
class StackedBarLineChart extends StatefulWidget {
  final List<StackedBarLineSlot> slots;
  final List<Color> segmentColors;

  /// Les teintes de la tranche en cours ; à défaut, [segmentColors].
  final List<Color>? currentSegmentColors;
  final int? currentIndex;
  final Color lineColor;
  final Color accentColor;
  final List<String> Function(int index)? tooltipLines;
  final String semanticsLabel;
  final double minHeight;

  /// Au survol ou au toucher, les autres barres pâlissent
  /// ([AppMotion.fast]). Faux — le défaut — : seule la bande de survol.
  final bool dimOthersOnHover;

  const StackedBarLineChart({
    super.key,
    required this.slots,
    required this.segmentColors,
    this.currentSegmentColors,
    this.currentIndex,
    this.lineColor = AppColors.terreCuite,
    this.accentColor = AppColors.terreCuite,
    this.tooltipLines,
    required this.semanticsLabel,
    this.minHeight = AppDimensions.stackedChartMinHeight,
    this.dimOthersOnHover = false,
  });

  @override
  State<StackedBarLineChart> createState() => _StackedBarLineChartState();
}

class _StackedBarLineChartState extends State<StackedBarLineChart> {
  int? _hovered;
  int? _lastHovered;

  @override
  Widget build(BuildContext context) {
    String format(double v) => formatCount(v);

    // Le peintre écrit lui-même ses libellés : sans le style ambiant, ils
    // sortiraient dans la police par défaut et non dans celle du thème.
    final caption = DefaultTextStyle.of(
      context,
    ).style.merge(AppTextStyles.caption);
    final style = StackedBarLineStyle(
      segmentColors: widget.segmentColors,
      currentSegmentColors: widget.currentSegmentColors ?? widget.segmentColors,
      lineColor: widget.lineColor,
      accentColor: widget.accentColor,
      axisStyle: caption.copyWith(
        color: AppColors.textSecondary,
        fontFeatures: AppTextStyles.tabularFigures,
      ),
      valueStyle: caption.copyWith(
        color: AppColors.bleuProfond,
        fontWeight: FontWeight.w700,
        fontFeatures: AppTextStyles.tabularFigures,
      ),
      accentStyle: caption.copyWith(
        color: widget.accentColor,
        fontWeight: FontWeight.w700,
        fontFeatures: AppTextStyles.tabularFigures,
      ),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    );

    return Semantics(
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = ChartHeight.forWidth(width, min: widget.minHeight);
          final layout = _layoutFor(Size(width, height), style, format);
          final pitch = layout.pitch;
          // L'écart se règle sur le libellé le plus large : « sem. 01/08 »
          // sous vingt semaines se chevauchait avec un écart fixe.
          final spacing = style.axisLabelSpacing([
            for (final s in widget.slots) s.label,
          ]);
          final visible = visibleBottomLabels(
            count: widget.slots.length,
            step: chartLabelStep(
              count: widget.slots.length,
              width: layout.plot.width,
              minSpacing: spacing,
            ),
            current: widget.currentIndex,
            pitch: pitch,
            minSpacing: spacing,
          );
          int? slotOf(Offset p) => slotAt(
            p.dx,
            plotLeft: layout.plot.left,
            pitch: pitch,
            count: widget.slots.length,
          );

          return MouseRegion(
            onHover: (e) => _hover(slotOf(e.localPosition)),
            onExit: (_) => _hover(null),
            child: GestureDetector(
              onTapUp: (d) {
                final i = slotOf(d.localPosition);
                _hover(i == _hovered ? null : i);
              },
              child: SizedBox(
                width: width,
                height: height,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ChartEntrance(
                      builder: (context, motion) =>
                          TweenAnimationBuilder<double>(
                            tween: Tween(
                              end: widget.dimOthersOnHover && _hovered != null
                                  ? 1
                                  : 0,
                            ),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : AppMotion.fast,
                            curve: AppMotion.outCurve,
                            builder: (context, dim, _) => CustomPaint(
                              size: Size(width, height),
                              painter: StackedBarLinePainter(
                                slots: widget.slots,
                                layout: layout,
                                style: style,
                                currentIndex: widget.currentIndex,
                                hoveredIndex: _hovered,
                                visibleLabels: visible,
                                format: format,
                                progress: motion.progress,
                                dim: dim,
                                dimIndex: _hovered ?? _lastHovered,
                              ),
                            ),
                          ),
                    ),
                    if (_hovered != null && widget.tooltipLines != null)
                      _tooltip(layout, _hovered!, width),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _hover(int? index) {
    if (index == _hovered) return;
    setState(() {
      // La tranche quittée reste nette le temps que les autres reprennent
      // leur teinte.
      if (_hovered != null) _lastHovered = _hovered;
      _hovered = index;
    });
  }

  StackedBarLineLayout _layoutFor(
    Size size,
    StackedBarLineStyle style,
    String Function(double) format,
  ) {
    final slots = widget.slots;
    final axis = NiceAxis.forMax(
      slots.fold<double>(0, (m, s) => math.max(m, s.total)),
    );
    final lineMax = slots.fold<double>(
      0,
      (m, s) => math.max(m, s.lineValue ?? 0),
    );
    final leftWidth =
        style.paintText(format(axis.max), style.axisStyle).width +
        AppDimensions.stackedChartAxisGap;
    final rightWidth = lineMax <= 0
        ? 0.0
        : style.paintText(format(lineMax), style.accentStyle).width +
              AppDimensions.stackedChartAxisGap;
    final labelHeight = style.paintText('0', style.valueStyle).height;
    final bottomHeight =
        style.paintText('0', style.axisStyle).height +
        AppDimensions.stackedChartAccentHeight +
        AppDimensions.stackedChartLabelGap * 2;
    final plot = Rect.fromLTRB(
      leftWidth,
      labelHeight + AppDimensions.stackedChartLabelGap * 2,
      math.max(leftWidth + 1, size.width - rightWidth),
      math.max(labelHeight + 1, size.height - bottomHeight),
    );
    final pitch = slots.isEmpty ? plot.width : plot.width / slots.length;
    final barWidth = (pitch * AppDimensions.enrollmentStatsChartBarWidthRatio)
        .clamp(
          AppDimensions.enrollmentStatsChartBarMinWidth,
          AppDimensions.enrollmentStatsChartBarMaxWidth,
        )
        .toDouble();
    return StackedBarLineLayout(
      plot: plot,
      pitch: pitch,
      barWidth: barWidth,
      axis: axis,
      lineMax: lineMax,
    );
  }

  Widget _tooltip(StackedBarLineLayout layout, int index, double width) {
    final lines = widget.tooltipLines!(index);
    final x = layout.centerX(index);
    final onRight = x < layout.plot.center.dx;
    return Positioned(
      top: layout.plot.top,
      left: onRight ? x + layout.pitch / 2 : null,
      right: onRight ? null : width - (x - layout.pitch / 2),
      child: IgnorePointer(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.stackedChartTooltipMaxWidth,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.bleuProfond,
              borderRadius: BorderRadius.circular(
                AppDimensions.enrollmentStatsChartPaceBorderRadius,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spacingS),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < lines.length; i++)
                    Text(
                      lines[i],
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.surfaceRaised,
                        fontWeight: i == 0 ? FontWeight.w700 : null,
                        fontFeatures: AppTextStyles.tabularFigures,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
