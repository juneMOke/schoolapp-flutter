import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_switch.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_banner_stepper.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_time_format.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/bloc/teacher_week_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/widgets/teacher_picker.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_view_mode.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de l'emploi du temps : la semaine et sa charge, Semaine / Jour,
/// les flèches de semaine et, pour la direction, la « Vue professeur ».
class TeacherTimetableHero extends StatelessWidget {
  final TeacherWeekState state;
  final TeacherWeekCubit cubit;
  final ScheduleViewMode mode;

  const TeacherTimetableHero({
    super.key,
    required this.state,
    required this.cubit,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = AgendaHero.isNarrow(context);
    final monday = state.monday;
    final held = state.status == TeacherWeekStatus.ready
        ? state.shown?.held
        : null;
    final count = held == null ? 0 : ScheduleTimeFormat.sessionCount(held);
    final weeks = CalendarDays.between(state.thisWeek, monday) ~/ 7;
    final stepper = CoursBannerStepper(
      expand: narrow,
      label: weeks == 0
          ? l10n.classTimetableThisWeek
          : state.week == null
          ? l10n.agdTtResume
          : weeks > 0
          ? l10n.agdTtWeeksAhead(weeks)
          : l10n.agdTtWeeksAgo(-weeks),
      previousTooltip: l10n.classTimetablePreviousWeek,
      nextTooltip: l10n.classTimetableNextWeek,
      onPrevious: () => unawaited(cubit.shiftWeek(-1)),
      onNext: () => unawaited(cubit.shiftWeek(1)),
      home: weeks == 0
          ? null
          : (l10n.agdTtToday, () => unawaited(cubit.goToday())),
    );
    final picker = state.teachers.isEmpty
        ? null
        : TeacherPicker(
            teachers: state.teachers,
            selected: state.teacher,
            onSelected: (id) => unawaited(cubit.selectTeacher(id)),
          );
    return AgendaHero(
      eyebrow: l10n.scheduleEyebrow,
      title:
          '${TimetableDates.week(context, monday)} '
          '${CalendarDays.addDays(monday, 5).year}',
      subtitle: count == 0
          ? null
          : l10n.scheduleLoadSummary(
              count,
              ScheduleTimeFormat.totalCourseHours(held!),
            ),
      action: ResultsBannerSwitch<ScheduleViewMode>(
        semanticsLabel: l10n.scheduleViewToggleSemantics,
        selected: mode,
        onSelected: cubit.setMode,
        options: [
          (
            value: ScheduleViewMode.week,
            icon: Icons.calendar_view_week_rounded,
            label: l10n.scheduleViewWeek,
          ),
          (
            value: ScheduleViewMode.day,
            icon: Icons.view_day_rounded,
            label: l10n.scheduleViewDay,
          ),
        ],
      ),
      blocks: [
        if (narrow) ...[
          ?picker,
          stepper,
        ] else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: AppSpacing.lg,
            children: [
              stepper,
              if (picker != null)
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppDimensions.crsTeacherPickerWidth,
                    ),
                    child: picker,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
