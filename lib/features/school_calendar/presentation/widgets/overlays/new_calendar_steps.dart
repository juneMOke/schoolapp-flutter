import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/new_calendar_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'avancement des deux étapes, en deux traits.
class NewCalendarSteps extends StatelessWidget {
  final int done;

  const NewCalendarSteps({super.key, required this.done});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      spacing: AppSpacing.tight,
      children: [
        for (var i = 1; i <= 2; i++)
          Expanded(
            child: AnimatedContainer(
              duration: etDuration(context, AppMotion.layout),
              height: AppDimensions.agdCalStepBar,
              decoration: BoxDecoration(
                color: i <= done
                    ? AppColors.terreCuite
                    : AppColors.agdCalStepOff,
                borderRadius: AppRadius.brPill,
              ),
            ),
          ),
      ],
    ),
  );
}

/// Étape 1 : les années libres, une par ligne.
class NewCalendarChoice extends StatelessWidget {
  /// `null` tant que le serveur n'a pas répondu.
  final List<NewCalendarYear>? years;

  /// La demande a échoué : l'erreur et « Réessayer » se lisent dessous.
  final bool failed;
  final NewCalendarYear? selected;
  final ValueChanged<NewCalendarYear> onSelect;

  const NewCalendarChoice({
    super.key,
    required this.years,
    required this.failed,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final list = years;
    final tip = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (list == null && !failed)
          Semantics(
            label: l10n.schoolCalendarLoading,
            child: const EteeloSkeletonBox(
              height: AppDimensions.agdCalYearTile,
              borderRadius: AppRadius.brLg,
            ),
          ),
        if (list != null && list.isEmpty)
          Text(l10n.schoolCalendarNewNoYear, style: AppTypography.bodyMedium),
        for (final year in list ?? const <NewCalendarYear>[])
          _YearTile(
            year: year,
            selected: year == selected,
            onTap: () => onSelect(year),
          ),
        Text(l10n.schoolCalendarNewTip, style: tip),
      ],
    );
  }
}

class _YearTile extends StatelessWidget {
  final NewCalendarYear year;
  final bool selected;
  final VoidCallback onTap;

  const _YearTile({
    required this.year,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final integrated = year.framework == FrameworkState.integrated;
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: EtPressable(
          onTap: onTap,
          borderRadius: AppRadius.brLg,
          child: AnimatedContainer(
            duration: etDuration(context, AppMotion.medium),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.terreCuiteSoft
                  : AppColors.surfaceRaised,
              borderRadius: AppRadius.brLg,
              border: Border.all(
                color: selected ? AppColors.terreCuite : AppColors.border,
              ),
            ),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Container(
                  width: AppDimensions.agdCalYearMedallion,
                  height: AppDimensions.agdCalYearMedallion,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.terreCuite
                        : AppColors.calendarCardArchivedAccent,
                    borderRadius: AppRadius.brMd,
                  ),
                  child: const Icon(
                    Icons.calendar_today_outlined,
                    size: AppDimensions.agdCalMedallionIcon,
                    color: AppColors.textOnDark,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        year.yearLabel,
                        style: AppTypography.calendarCardYear.copyWith(
                          color: AppColors.bleuProfond,
                        ),
                      ),
                      Text(
                        integrated
                            ? l10n.agdCalFrameworkPublished
                            : l10n.agdCalFrameworkNotYet,
                        style: AppTypography.labelMedium.copyWith(
                          color: integrated
                              ? AppColors.bleuArdoise
                              : AppColors.calendarDraftInk,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.check_circle_outline_rounded
                      : Icons.circle_outlined,
                  color: selected
                      ? AppColors.terreCuite
                      : AppColors.borderStrong,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
