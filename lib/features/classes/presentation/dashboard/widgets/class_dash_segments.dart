import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

part 'class_dash_segment_tile.dart';

class ClassDashSegment<T> {
  final T value;
  final String label;

  /// Le nom entier, quand [label] est un code.
  final String? fullLabel;
  final int count;
  final IconData? icon;
  final Color tone;

  /// Un point de couleur devant le libellé.
  final Color? dot;

  const ClassDashSegment({
    required this.value,
    required this.label,
    required this.count,
    required this.tone,
    this.fullLabel,
    this.icon,
    this.dot,
  });
}

/// Un choix à pastille glissante : libellé, nombre, soulignement à la couleur
/// du choix. Chaque choix prend la largeur de son texte ; le rail défile de
/// côté quand il ne tient pas.
class ClassDashSegments<T> extends StatelessWidget {
  final T selected;
  final List<ClassDashSegment<T>> segments;
  final ValueChanged<T> onSelected;
  final String semanticLabel;

  /// Le soulignement et le nombre à la couleur du choix.
  final bool colored;

  const ClassDashSegments({
    super.key,
    required this.selected,
    required this.segments,
    required this.onSelected,
    required this.semanticLabel,
    this.colored = true,
  });

  static final _style = AppTypography.finance.copyWith(
    fontWeight: FontWeight.w600,
  );
  static final _countStyle = AppTypography.labelSmall.copyWith(
    fontWeight: FontWeight.w700,
  );

  double _measure(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }

  double _width(BuildContext context, ClassDashSegment<T> s) {
    final badge =
        _measure(context, '${s.count}', _countStyle) +
        2 * AppDimensions.clsDashBadgePad;
    return 2 * AppDimensions.clsDashSegmentPad +
        _measure(context, s.label, _style) +
        AppSpacing.sm +
        (badge < AppDimensions.clsDashBadgeMin
            ? AppDimensions.clsDashBadgeMin
            : badge) +
        (s.icon == null ? 0 : AppDimensions.clsDashIcon + AppSpacing.tight) +
        (s.dot == null ? 0 : AppDimensions.clsDashDot + AppSpacing.tight);
  }

  @override
  Widget build(BuildContext context) {
    const inset = AppDimensions.clsDashSegmentInset;
    final widths = [for (final s in segments) _width(context, s)];
    final at = segments.indexWhere((s) => s.value == selected);
    final start = widths.take(at < 0 ? 0 : at).fold(inset, (a, b) => a + b);
    final height = pointerTarget(
      context,
      AppDimensions.clsDashSegment + 2 * inset,
    );
    final rail = Container(
      width: widths.fold<double>(2 * inset, (a, b) => a + b),
      height: height,
      decoration: const BoxDecoration(
        color: AppColors.clsDashRail,
        borderRadius: AppRadius.brLg,
      ),
      child: Stack(
        children: [
          if (at >= 0)
            AnimatedPositionedDirectional(
              duration: etDuration(context, AppMotion.modeSwitch),
              curve: AppMotion.glide,
              start: start,
              width: widths[at],
              top: inset,
              bottom: inset,
              child: _Pill(tone: segments[at].tone, underlined: colored),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: inset),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, segment) in segments.indexed)
                  SizedBox(
                    width: widths[i],
                    child: _SegmentTile<T>(
                      segment: segment,
                      selected: i == at,
                      colored: colored,
                      onTap: () => onSelected(segment.value),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: rail,
      ),
    );
  }
}
