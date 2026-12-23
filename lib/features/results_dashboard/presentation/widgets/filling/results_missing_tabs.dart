import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Par cours 5 · Par élève 11 ».
class ResultsMissingTabs extends StatelessWidget {
  final bool byStudent;
  final int courses;
  final int students;
  final ValueChanged<bool> onChanged;

  const ResultsMissingTabs({
    super.key,
    required this.byStudent,
    required this.courses,
    required this.students,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.rdNeutralSoft,
        borderRadius: AppRadius.brMd,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs - 1),
        child: Row(
          children: [
            _tab(context, l10n.rdByCourse, courses, false),
            _tab(context, l10n.rdByStudent, students, true),
          ],
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, String label, int count, bool value) {
    final on = value == byStudent;
    final style = AppTypography.resultsBannerControl.copyWith(
      color: on ? AppColors.bleuProfond : AppColors.textSecondary,
      fontWeight: on ? FontWeight.w600 : FontWeight.w500,
    );
    return Flexible(
      child: Semantics(
        button: true,
        selected: on,
        inMutuallyExclusiveGroup: true,
        child: AnimatedContainer(
          duration: resultsMotion(context) ? AppMotion.medium : Duration.zero,
          decoration: BoxDecoration(
            color: on ? AppColors.surfaceRaised : Colors.transparent,
            borderRadius: BorderRadius.circular(
              AppDimensions.rdFriseCellRadius,
            ),
            boxShadow: on ? AppElevation.shadowKpi : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(
                AppDimensions.rdFriseCellRadius,
              ),
              onTap: () => onChanged(value),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: pointerTarget(context, AppSpacing.xxl),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.tight),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: on
                              ? AppColors.rdNeutralSoft
                              : AppColors.surfaceRaised,
                          borderRadius: AppRadius.brPill,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.tight,
                            vertical: 1,
                          ),
                          child: Text(
                            '$count',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.bleuProfond,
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
        ),
      ),
    );
  }
}
