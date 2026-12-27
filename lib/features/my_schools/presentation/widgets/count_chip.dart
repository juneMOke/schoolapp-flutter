import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// « Argent 6 », « ● À surveiller 8 » : un choix parmi plusieurs, avec ce
/// qu'il montrerait.
class CountChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final Color? dot;
  final VoidCallback onTap;

  const CountChip({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.dot,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    inMutuallyExclusiveGroup: true,
    label: '$label, $count',
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: selected ? AppColors.bleuArdoiseSoft : AppColors.surfaceRaised,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? AppColors.bleuArdoise
              : AppColors.finCollectFieldBorder,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: pointerTarget(context, 34),
            minWidth: AppDimensions.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (dot != null) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: dot,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(dimension: 8),
                  ),
                  const SizedBox(width: AppSpacing.tight),
                ],
                Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13,
                    letterSpacing: 0,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? AppColors.bleuProfond
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 7),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.surfaceRaised
                        : AppColors.surfaceAlt,
                    borderRadius: AppRadius.brPill,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: Text(
                      '$count',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
