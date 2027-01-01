import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

part 'agenda_segmented_parts.dart';

/// Un choix d'une [AgendaSegmented].
class AgendaSegment<T> {
  final T value;
  final String label;
  final IconData? icon;

  /// La pastille de nombre (« Secondaire 5 »).
  final int? count;

  const AgendaSegment(this.value, this.label, {this.icon, this.count});
}

/// La bascule des écrans d'Agenda : rail gris, choix actif sur carte blanche
/// souligné de [accent] (terre cuite pour une vue, bleu pour un filtre). Elle
/// défile quand elle ne tient pas ; chaque choix garde 48 dp sous le doigt.
class AgendaSegmented<T> extends StatelessWidget {
  final T value;
  final List<AgendaSegment<T>> segments;
  final ValueChanged<T> onChanged;
  final Color accent;

  /// Ce que la bascule choisit, pour un lecteur d'écran.
  final String semanticLabel;

  const AgendaSegmented({
    super.key,
    required this.value,
    required this.segments,
    required this.onChanged,
    required this.semanticLabel,
    this.accent = AppColors.bleuProfond,
  });

  static const _railInset =
      (AppDimensions.minTouchTarget -
          AppDimensions.agendaSegmentHeight -
          2 * AppDimensions.agendaSegmentPad) /
      2;

  /// La largeur d'un choix, mesurée : la pastille glisse d'une place à l'autre.
  double _width(BuildContext context, AgendaSegment<T> s) {
    double text(String value, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(
          text: value,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final width = painter.width.ceilToDouble();
      painter.dispose();
      return width;
    }

    var width =
        2 * AppSpacing.md + text(s.label, AppTypography.resultsBannerControl);
    if (s.icon != null) {
      width += AppDimensions.agendaSegmentIcon + AppSpacing.tight;
    }
    if (s.count case final count?) {
      width +=
          AppSpacing.tight +
          math.max(
            AppDimensions.agendaSegmentCount,
            text('$count', _Count.style) + 2 * AppSpacing.xs,
          );
    }
    return math.max(width, AppDimensions.minTouchTarget);
  }

  @override
  Widget build(BuildContext context) {
    final widths = [for (final s in segments) _width(context, s)];
    final at = segments.indexWhere((s) => s.value == value);
    const height = AppDimensions.agendaSegmentHeight;
    var start = AppDimensions.agendaSegmentPad;
    for (var i = 0; i < at; i++) {
      start += widths[i];
    }
    return _rail([
      if (at >= 0)
        AnimatedPositionedDirectional(
          duration: etDuration(context, AppMotion.modeSwitch),
          curve: AppMotion.glide,
          start: start,
          width: widths[at],
          top: 0,
          bottom: 0,
          child: Center(
            child: _Pill(accent: accent, height: height),
          ),
        ),
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.agendaSegmentPad,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, segment) in segments.indexed)
              SizedBox(
                width: widths[i],
                child: _Segment<T>(
                  segment: segment,
                  selected: i == at,
                  accent: accent,
                  onTap: () {
                    if (segment.value != value) onChanged(segment.value);
                  },
                ),
              ),
          ],
        ),
      ),
    ]);
  }

  Widget _rail(List<Widget> children) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Stack(
        children: [
          const Positioned.fill(
            top: _railInset,
            bottom: _railInset,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.agendaRail,
                borderRadius: BorderRadius.all(
                  Radius.circular(AppDimensions.agendaSegmentRailRadius),
                ),
              ),
            ),
          ),
          ...children,
        ],
      ),
    ),
  );
}
