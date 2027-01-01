import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';

/// Un choix en carte : exclusif (rond) ou cumulable (case).
class PayrollConfigChoice extends StatelessWidget {
  final String title;
  final String? hint;
  final IconData icon;
  final bool selected;

  /// Plusieurs cartes se cochent ensemble.
  final bool multiple;
  final Color tone;
  final VoidCallback? onTap;

  const PayrollConfigChoice({
    super.key,
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.hint,
    this.multiple = false,
    this.tone = AppColors.bleuArdoise,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    checked: multiple ? selected : null,
    selected: multiple ? null : selected,
    inMutuallyExclusiveGroup: !multiple,
    button: true,
    enabled: onTap != null,
    child: Material(
      color: selected ? tone.withValues(alpha: 0.08) : AppColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brLg,
        side: BorderSide(color: selected ? tone : AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                Icon(
                  !multiple
                      ? selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded
                      : selected
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: AppSpacing.xl,
                  color: selected ? tone : AppColors.textMutedAa,
                ),
                Icon(icon, size: AppSpacing.lg, color: tone),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.financeInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (hint case final text?) PayrollConfigHint(text),
                    ],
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
