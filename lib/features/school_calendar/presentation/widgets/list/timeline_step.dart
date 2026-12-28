import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/school_calendar_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_nature_style.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar_date_chip.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/crescent_accent.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un rendez-vous de la frise : son point sur la ligne (plein s'il est en
/// cours), puis sa carte : date, intitulé, « Examens · 10 j », « En cours »
/// ou « Dans 4 jours ».
class TimelineStep extends StatelessWidget {
  final CalendarElement element;
  final DateTime today;
  final VoidCallback onTap;

  const TimelineStep({
    super.key,
    required this.element,
    required this.today,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = element.nature.tone;
    final started = !element.startDate.isAfter(today);
    final nature = l10n.schoolCalendarItemDays(
      CalendarLabels.natureShort(l10n, element.nature),
      element.durationDays,
    );
    final due = started
        ? l10n.schoolCalendarWhen('now')
        : l10n.schoolCalendarDueIn(
            CalendarDays.between(today, element.startDate),
          );
    final dates = CalendarLabels.dates(context, element);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        end: AppDimensions.agdCalStepGap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: AppDimensions.agdCalRail,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                width: AppDimensions.agdCalNode,
                height: AppDimensions.agdCalNode,
                margin: const EdgeInsetsDirectional.only(
                  start: AppDimensions.agdCalNodeInset,
                ),
                decoration: BoxDecoration(
                  color: started ? tone.tone : AppColors.surfaceRaised,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: tone.tone,
                    width: AppDimensions.agdCalNodeStroke,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Semantics(
              button: true,
              label: '${element.title}. $nature. $dates. $due',
              onTap: onTap,
              excludeSemantics: true,
              child: EtHoverLift(
                borderRadius: AppRadius.brLg,
                builder: (context, _) => EtPressable(
                  onTap: onTap,
                  borderRadius: AppRadius.brLg,
                  child: _card(tone, started, nature, due),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(
    CalendarNatureTone tone,
    bool started,
    String nature,
    String due,
  ) => CustomPaint(
    foregroundPainter: CrescentAccent(
      color: tone.tone,
      radius: AppRadius.brLg,
      top: false,
    ),
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.md - AppSpacing.xs / 2),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            if (started) tone.soft else AppColors.surfaceRaised,
            AppColors.surfaceRaised,
          ],
        ),
        borderRadius: AppRadius.brLg,
        border: Border.all(
          color: tone.tone.withValues(
            alpha: AppDimensions.calendarToneBorderOpacity,
          ),
        ),
      ),
      child: Row(
        spacing: AppSpacing.sm + AppSpacing.xs / 2,
        children: [
          CalendarDateChip(
            date: element.startDate,
            tone: tone,
            strong: started,
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  element.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  nature,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  due,
                  style: AppTypography.labelSmall.copyWith(
                    color: tone.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
