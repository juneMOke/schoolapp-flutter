import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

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

  @override
  Widget build(BuildContext context) => Semantics(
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
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.agendaSegmentPad,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final segment in segments)
                  _Segment<T>(
                    segment: segment,
                    selected: segment.value == value,
                    accent: accent,
                    onTap: () {
                      if (segment.value != value) onChanged(segment.value);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Segment<T> extends StatelessWidget {
  final AgendaSegment<T> segment;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _Segment({
    required this.segment,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = selected ? AppColors.textPrimary : AppColors.textSecondary;
    final radius = BorderRadius.circular(AppDimensions.agendaSegmentRadius);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
            minWidth: AppDimensions.minTouchTarget,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: AnimatedContainer(
              duration: etDuration(context, AppMotion.standard),
              constraints: const BoxConstraints(
                minHeight: AppDimensions.agendaSegmentHeight,
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(
                color: selected ? AppColors.surfaceRaised : null,
                borderRadius: radius,
                boxShadow: selected
                    ? [
                        BoxShadow(color: accent, offset: const Offset(0, 1.5)),
                        ...AppElevation.shadowRaised,
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.tight,
                children: [
                  if (segment.icon case final icon?)
                    Icon(
                      icon,
                      size: AppDimensions.agendaSegmentIcon,
                      color: selected ? accent : ink,
                    ),
                  Text(
                    segment.label,
                    style: AppTypography.resultsBannerControl.copyWith(
                      color: ink,
                    ),
                  ),
                  if (segment.count case final count?)
                    _Count(count, selected: selected, accent: accent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  final int count;
  final bool selected;
  final Color accent;

  const _Count(this.count, {required this.selected, required this.accent});

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(
      minWidth: AppDimensions.agendaSegmentCount,
      minHeight: AppDimensions.agendaSegmentCount,
    ),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    decoration: BoxDecoration(
      color: selected ? accent : AppColors.agendaSegmentCount,
      borderRadius: AppRadius.brPill,
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Text(
        '$count',
        style: AppTypography.labelSmall.copyWith(
          color: selected ? AppColors.textOnDark : AppColors.textSecondary,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
