import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope_options.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_nature_style.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/elements/calendar_element_parts.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/elements/calendar_element_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un élément du jour, dans l'agenda : fond doux et liseré de sa nature, son
/// médaillon, l'intitulé, la source, la nature et les dates.
class CalendarDayCard extends StatelessWidget {
  final CalendarElement element;
  final SchoolEventRecord? record;
  final CalendarScopeOptions scopes;
  final VoidCallback onTap;

  const CalendarDayCard({
    super.key,
    required this.element,
    required this.record,
    required this.scopes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = element.nature.tone;
    final title = CalendarLabels.title(l10n, element);
    final dates = CalendarLabels.dates(context, element);
    final meta = [
      CalendarLabels.natureShort(l10n, element.nature),
      dates,
      if (element.scope is! SchoolScope)
        CalendarLabels.scope(l10n, element.scope, scopes),
    ].join(' · ');
    return EteeloActivatable(
      onActivate: onTap,
      semanticLabel: '$title, $dates',
      builder: (context, highlight) => Container(
        clipBehavior: Clip.antiAlias,
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        decoration: BoxDecoration(
          color: tone.soft,
          borderRadius: AppRadius.brLg,
          border: Border.all(
            color: tone.tone.withValues(
              alpha: highlight.any
                  ? 1
                  : AppDimensions.calendarToneBorderOpacity,
            ),
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  Container(
                    width: AppDimensions.agdYearDayMedallion,
                    height: AppDimensions.agdYearDayMedallion,
                    decoration: BoxDecoration(
                      color: tone.tone,
                      borderRadius: AppRadius.brMd,
                    ),
                    child: Icon(
                      tone.icon,
                      size: AppDimensions.agdYearDayMedallionIcon,
                      color: AppColors.textOnDark,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTypography.calendarRowTitle.copyWith(
                            color: AppColors.bleuProfond,
                          ),
                        ),
                        Row(
                          spacing: AppSpacing.xs,
                          children: [
                            CalendarSourceMark(element),
                            Expanded(
                              child: Text(
                                meta,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        ...CalendarRowStatus.lines(context, element, record),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.visibility_outlined,
                    size: AppDimensions.agdYearDayMedallionIcon,
                    color: tone.ink,
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: AppDimensions.calendarListAccent,
              child: ColoredBox(color: tone.tone),
            ),
          ],
        ),
      ),
    );
  }
}
