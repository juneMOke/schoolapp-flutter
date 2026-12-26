import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un choix de [HrSegments] : son nom, et s'il y a lieu sa pastille de couleur
/// et son compte.
typedef HrSegment<T> = ({T value, String label, Color? dot, int? count});

/// Un rail de choix exclusifs, l'actif en blanc (« Tous 14 · ● Enseignant 7 »,
/// « Nom · Plus anciens »). Trop large pour l'écran, il défile de côté.
class HrSegments<T> extends StatelessWidget {
  final List<HrSegment<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final String semanticsLabel;

  const HrSegments({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticsLabel,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.finFeesDateSoft,
        borderRadius: AppRadius.brMd,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.brMd,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.rtbSegmentInset,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in options)
                _Segment(
                  option: option,
                  selected: option.value == selected,
                  onTap: () => onSelected(option.value),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Segment<T> extends StatelessWidget {
  final HrSegment<T> option;
  final bool selected;
  final VoidCallback onTap;

  const _Segment({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final count = option.count;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: count == null
          ? option.label
          : '${option.label}, ${formatCount(count)}',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brSm,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: AnimatedContainer(
            duration: still ? Duration.zero : AppMotion.fast,
            curve: AppMotion.outCurve,
            margin: const EdgeInsets.symmetric(
              vertical: AppDimensions.rtbSegmentInset,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            constraints: const BoxConstraints(
              minHeight:
                  AppDimensions.minTouchTarget -
                  2 * AppDimensions.rtbSegmentInset,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColors.surfaceRaised : null,
              borderRadius: AppRadius.brSm,
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: AppColors.rtbPanelShadow,
                        blurRadius: AppDimensions.rtbSegmentShadowBlur,
                        offset: Offset(0, AppDimensions.rtbSegmentShadowY),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (option.dot case final dot?) ...[
                  Container(
                    width: AppDimensions.hrDotSize,
                    height: AppDimensions.hrDotSize,
                    decoration: BoxDecoration(
                      color: dot,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.tight),
                ],
                Text(
                  option.label,
                  style: AppTypography.calendarRowTitleSmall.copyWith(
                    color: selected
                        ? AppColors.financeInk
                        : AppColors.textSecondary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: AppSpacing.tight),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.tight,
                      vertical: AppSpacing.xs / 2,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.finFeesDateSoft
                          : AppColors.surfaceRaised,
                      borderRadius: AppRadius.brPill,
                    ),
                    child: Text(
                      formatCount(count),
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.financeInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
