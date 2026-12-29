import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/picker/class_status_dot.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe du choix : son nom et son état ; la classe choisie passe à la
/// terre cuite.
class ClassChip extends StatelessWidget {
  final String name;
  final TimetableClassStatus status;
  final bool selected;
  final VoidCallback onTap;

  const ClassChip({
    super.key,
    required this.name,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  static final TextStyle textStyle = AppTypography.labelMedium.copyWith(
    fontWeight: FontWeight.w700,
  );

  /// Ce que la puce ajoute au texte de son nom.
  static const double chrome =
      2 * AppSpacing.gridGap + AppSpacing.sm + AppDimensions.agdTtDot + 2;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    inMutuallyExclusiveGroup: true,
    label: '$name, ${status.label(AppLocalizations.of(context)!)}',
    onTap: onTap,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brMd,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: AnimatedContainer(
            duration: etDuration(context, AppMotion.standard),
            constraints: const BoxConstraints(
              minHeight: AppDimensions.agdTtChipHeight,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gridGap,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColors.terreCuite : AppColors.surfaceRaised,
              borderRadius: AppRadius.brMd,
              border: Border.all(
                color: selected ? AppColors.terreCuite : AppColors.border,
              ),
              boxShadow: selected ? AppElevation.shadowCard : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                Flexible(
                  child: Text(
                    name,
                    style: textStyle.copyWith(
                      color: selected
                          ? AppColors.textOnDark
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                ClassStatusDot(
                  color: selected ? AppColors.agdTtDotSelected : status.color,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
