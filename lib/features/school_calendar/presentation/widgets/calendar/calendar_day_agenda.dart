import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_actions_row.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_day_card.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_day_strip.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_month_nav.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La vue Agenda du téléphone, à la place de la grille du mois : les jours en
/// bandeau, puis ce que contient le jour choisi.
class CalendarDayAgenda extends StatelessWidget {
  final SchoolCalendarState state;
  final SchoolCalendarCubit cubit;
  final List<CalendarElement> visible;
  final bool canWrite;
  final CalendarActions actions;

  const CalendarDayAgenda({
    super.key,
    required this.state,
    required this.cubit,
    required this.visible,
    required this.canWrite,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final day = state.agendaDay;
    final calendar = state.calendar;
    if (day == null || calendar == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final today = CalendarDays.of(state.today);
    final last = DateTime.utc(day.year, day.month + 1, 0).day;
    final listed = [
      for (final e in visible)
        if (e.covers(day)) e,
    ];
    final title = CalendarLabels.weekdayLong(context, day);
    VoidCallback? go(int delta) {
      final next = CalendarDays.addDays(day, delta);
      return CalendarDays.within(next, calendar.startDate, calendar.endDate)
          ? () => cubit.showDay(next)
          : null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalendarDayStrip(
          days: [
            for (var d = 1; d <= last; d++)
              DateTime.utc(day.year, day.month, d),
          ],
          selected: day,
          today: today,
          elements: visible,
          onSelect: cubit.showDay,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  day == today ? l10n.agdYearDayToday(title) : title,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.bleuProfond,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            CalendarArrowButton(
              icon: Icons.chevron_left_rounded,
              tooltip: l10n.agdYearPreviousDay,
              onPressed: go(-1),
            ),
            CalendarArrowButton(
              icon: Icons.chevron_right_rounded,
              tooltip: l10n.agdYearNextDay,
              onPressed: go(1),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final e in listed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: CalendarDayCard(
              element: e,
              record: state.recordOf(e.id),
              scopes: state.scopes,
              onTap: () => actions.openElement(e),
            ),
          ),
        if (listed.isEmpty)
          Container(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.schoolCalendarNothingThisDay,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          ),
        if (canWrite &&
            CalendarDays.within(day, calendar.startDate, calendar.endDate))
          EteeloButton.secondary(
            label: l10n.schoolCalendarAddOn(
              CalendarLabels.dayLong(context, day),
            ),
            icon: Icons.add_rounded,
            size: EteeloButtonSize.regular,
            onPressed: () => actions.addOn(day),
          ),
      ],
    );
  }
}
