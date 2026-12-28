import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

class RailOption<T> {
  final T value;
  final String label;

  /// Dit à la place de [label] quand il est abrégé.
  final String? spoken;
  final IconData? icon;
  final int? count;

  const RailOption(
    this.value,
    this.label, {
    this.spoken,
    this.icon,
    this.count,
  });
}

/// Un rail de choix exclusifs : l'actif en blanc, souligné de [accent], son
/// compte sur la même couleur. Trop large, il défile de côté.
class ListsRail<T> extends StatelessWidget {
  final String semanticsLabel;
  final List<RailOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final Color accent;

  const ListsRail({
    super.key,
    required this.semanticsLabel,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.accent = AppColors.bleuArdoise,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticsLabel,
    child: ClipRRect(
      borderRadius: AppRadius.brMd,
      child: ColoredBox(
        color: AppColors.clsListTrack,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.rtbSegmentInset,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [for (final option in options) _segment(context, option)],
          ),
        ),
      ),
    ),
  );

  Widget _segment(BuildContext context, RailOption<T> option) {
    final active = option.value == selected;
    final spoken = option.spoken ?? option.label;
    final count = option.count;
    void pick() => active ? null : onSelected(option.value);
    return Semantics(
      button: true,
      selected: active,
      inMutuallyExclusiveGroup: true,
      label: count == null ? spoken : '$spoken, $count',
      onTap: pick,
      excludeSemantics: true,
      child: InkWell(
        onTap: pick,
        borderRadius: AppRadius.brSm,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: AnimatedContainer(
            duration: etReduceMotion(context) ? Duration.zero : AppMotion.fast,
            margin: const EdgeInsets.symmetric(
              vertical: AppDimensions.rtbSegmentInset,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            constraints: const BoxConstraints(
              minHeight:
                  AppDimensions.minTouchTarget -
                  2 * AppDimensions.rtbSegmentInset,
            ),
            // Le soulignement est une ombre franche : une bordure d'un seul
            // côté ne s'arrondit pas.
            decoration: BoxDecoration(
              color: active ? AppColors.surfaceRaised : null,
              borderRadius: AppRadius.brSm,
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: accent,
                        offset: const Offset(
                          0,
                          AppDimensions.clsListRailUnderline,
                        ),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                if (option.icon case final icon?)
                  Icon(
                    icon,
                    size: AppDimensions.detailMiniIconSize,
                    color: active ? accent : AppColors.textMuted,
                  ),
                Text(
                  option.label,
                  style: AppTypography.labelMedium.copyWith(
                    color: active
                        ? AppColors.financeInk
                        : AppColors.textSecondary,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (count != null) _count(count, active),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _count(int count, bool active) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.tight,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: active ? accent : AppColors.clsListPaperTray,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(
      '$count',
      style: AppTypography.labelSmall.copyWith(
        color: active ? AppColors.textOnDark : AppColors.textSecondary,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
