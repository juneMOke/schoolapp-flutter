import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête de la frise : médaillon, titre, année ; les deux flèches à
/// partir de 760.
class TimelineHeader extends StatelessWidget {
  final String yearLabel;
  final VoidCallback? onBack;
  final VoidCallback? onForward;

  const TimelineHeader({
    super.key,
    required this.yearLabel,
    this.onBack,
    this.onForward,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: AppSpacing.sm,
          children: [
            Container(
              width: AppDimensions.agdCalMedallion,
              height: AppDimensions.agdCalMedallion,
              decoration: BoxDecoration(
                color: AppColors.agdCalMedallion,
                borderRadius: AppRadius.brSm,
                border: Border.all(color: AppColors.agdCalMedallionBorder),
              ),
              child: const Icon(
                Icons.edit_calendar_outlined,
                size: AppDimensions.agdCalMedallionIcon,
                color: AppColors.terreCuite,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.schoolCalendarUpcomingSection,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    l10n.agdCalTimelineSubtitle(yearLabel),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (onBack case final back?)
              _Arrow(Icons.chevron_left_rounded, l10n.agdCalTimelineBack, back),
            if (onForward case final forward?)
              _Arrow(
                Icons.chevron_right_rounded,
                l10n.agdCalTimelineForward,
                forward,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        const SizedBox(
          height: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.agdCalRule, AppColors.agdCalRuleEnd],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Un bouton carré à coins doux ; 48 dp au doigt, 36 à la souris.
class _Arrow extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _Arrow(this.icon, this.tooltip, this.onPressed);

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon, size: AppDimensions.agdCalArrowIcon),
    style: IconButton.styleFrom(
      fixedSize: Size.square(pointerTarget(context, AppDimensions.agdCalArrow)),
      minimumSize: Size.zero,
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      foregroundColor: AppColors.bleuProfond,
      backgroundColor: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.brMd,
        side: BorderSide(color: AppColors.border),
      ),
    ),
  );
}

/// Le départ de la frise : le point or d'aujourd'hui et sa date.
class TimelineToday extends StatelessWidget {
  final DateTime today;

  const TimelineToday({super.key, required this.today});

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      children: [
        SizedBox(
          height: AppDimensions.agdCalRail,
          child: Center(
            child: _disc(
              AppDimensions.agdCalTodayHalo,
              AppColors.agdCalTodayHalo,
              _disc(
                AppDimensions.agdCalTodayRing,
                AppColors.surfaceRaised,
                _disc(AppDimensions.agdCalTodayDot, AppColors.orDoux, null),
              ),
            ),
          ),
        ),
        Text(
          AppLocalizations.of(context)!.schoolCalendarToday,
          textAlign: TextAlign.center,
          style: AppTypography.agdCalStrong.copyWith(
            fontSize: AppTypography.labelMedium.fontSize,
            color: AppColors.bleuProfond,
          ),
        ),
        Text(
          CalendarLabels.weekdayDay(context, today),
          textAlign: TextAlign.center,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    ),
  );

  Widget _disc(double size, Color color, Widget? child) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: child,
  );
}
