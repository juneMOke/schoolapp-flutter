import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_navigation.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_month.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_day_cell.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Le mois jour par jour » : du lundi au vendredi, un jour par case.
class AgentWindowCalendar extends StatelessWidget {
  final HrAttendanceAgentMonth month;

  /// `AAAA-MM-JJ`.
  final String today;

  const AgentWindowCalendar({
    super.key,
    required this.month,
    required this.today,
  });

  static const _week = DateTime.friday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final served = {for (final day in month.days) day.date: day};
    final days = SchoolDayCalendar.daysOf(
      month.month,
    ).where(SchoolDayCalendar.isWeekday).toList();
    final lead = days.isEmpty ? 0 : SchoolDayCalendar.weekdayOf(days.first) - 1;
    final cells = [
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (final (index, date) in days.indexed)
        EtRiseIn(
          key: ValueKey(date),
          delay: AppMotion.hrPresFileDayStep * index,
          duration: AppMotion.hrPresFileDay,
          offset: Offset.zero,
          fromScale: AppDimensions.hrPresFileDayFrom,
          child: AgentWindowDayCell(
            date: date,
            day: served[date],
            isToday: date == today,
            onOpen: served[date] == null || served[date]!.future
                ? null
                : () => HrPresenceNavigation.openRegister(context, day: date),
          ),
        ),
    ];
    return AgentWindowCard(
      icon: Icons.calendar_today_outlined,
      title: l10n.hrPresFileMonthTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.tight,
        children: [
          _row([
            for (var day = 1; day <= _week; day++)
              ExcludeSemantics(
                child: Text(
                  l10n.hrPresFileWeekday('$day'),
                  textAlign: TextAlign.center,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ),
          ]),
          for (var i = 0; i < cells.length; i += _week)
            _row(cells.skip(i).take(_week).toList()),
          const SizedBox(height: AppSpacing.xs / 2),
          const AgentWindowDayLegend(),
        ],
      ),
    );
  }

  static Widget _row(List<Widget> cells) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.tight,
    children: [
      for (var i = 0; i < _week; i++)
        Expanded(child: i < cells.length ? cells[i] : const SizedBox.shrink()),
    ],
  );
}
