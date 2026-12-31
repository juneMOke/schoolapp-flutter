import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_seance_key.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_cell.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_class_palette.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/bloc/teacher_week_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/teacher_marks.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/teacher_week.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/period_banners.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_day_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_legend.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_view_mode.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_week_grid.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/states/schedule_results_empty_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La semaine lue : la grille ou la journée, et la légende des classes.
class TeacherTimetableBoard extends StatefulWidget {
  final TeacherWeekState state;
  final TeacherWeekCubit cubit;
  final ScheduleViewMode mode;
  final DateTime Function() clock;

  /// Ouvre le journal d'une séance ; `null` : les séances ne s'ouvrent pas.
  final ValueChanged<JournalSeanceKey>? onOpenSeance;

  const TeacherTimetableBoard({
    super.key,
    required this.state,
    required this.cubit,
    required this.mode,
    required this.clock,
    required this.onOpenSeance,
  });

  @override
  State<TeacherTimetableBoard> createState() => _TeacherTimetableBoardState();
}

class _TeacherTimetableBoardState extends State<TeacherTimetableBoard> {
  /// « En cours » suit l'heure, « aujourd'hui » suit le jour.
  late final Timer _minute;

  /// Le sens du glissé : vers la semaine ou le jour d'après.
  bool _forward = true;

  @override
  void initState() {
    super.initState();
    _minute = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {});
      unawaited(widget.cubit.followDay());
    });
  }

  @override
  void didUpdateWidget(TeacherTimetableBoard old) {
    super.didUpdateWidget(old);
    final (a, b) = (_position(old), _position(widget));
    if (a != b) _forward = b > a;
  }

  /// La vue, puis la semaine, puis le jour, sur un même axe.
  static int _position(TeacherTimetableBoard w) =>
      w.state.monday.difference(DateTime.utc(2000)).inDays * 2 +
      (w.mode == ScheduleViewMode.day ? 1 + w.state.selectedDay.index : 0);

  @override
  void dispose() {
    _minute.cancel();
    super.dispose();
  }

  void Function(TimetableCell)? _opener(TeacherWeek week) {
    final open = widget.onOpenSeance;
    if (open == null) return null;
    return (cell) {
      for (final row in week.timetable.rows) {
        for (final MapEntry(key: day, value: here) in row.cells.entries) {
          if (here?.sessionId != cell.sessionId) continue;
          return open(
            JournalSeanceKey(
              coursId: cell.coursId,
              date: week.dateOf(day),
              timeSlotId: row.timeSlot.id,
            ),
          );
        }
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final week = state.shown;
    if (week == null || !week.hasSessions) {
      // La direction sans cours à elle vient regarder ceux d'un autre.
      if (state.teacher == null && state.teachers.isNotEmpty) {
        return const _PickTeacher();
      }
      return ScheduleResultsEmptyState(ofTeacher: state.teacher != null);
    }
    final palette = ScheduleClassPalette.ofTeacher(week.timetable, [
      for (final c in state.classes) c.id,
    ]);
    final marks = TeacherMarks.of(
      state,
      AppLocalizations.of(context)!,
      wallClock: SchoolTime.wallClock(widget.clock()),
    );
    final outOfYear = Weekday.values.every(week.isOutOfYear);
    final weekMode = widget.mode == ScheduleViewMode.week;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: etCascade([
        if (outOfYear) PeriodBanners(week: week.calendars.values.first),
        EtStepSwitcher(
          stepKey: (
            widget.mode,
            state.monday,
            weekMode ? null : state.selectedDay,
          ),
          forward: _forward,
          child: weekMode
              ? ScheduleWeekGrid(
                  timetable: week.timetable,
                  palette: palette,
                  today: state.todayWeekday,
                  dates: week.dates,
                  marks: marks,
                  onOpenCell: _opener(week),
                )
              : ScheduleDayView(
                  timetable: week.timetable,
                  palette: palette,
                  today: state.todayWeekday,
                  selectedDay: state.selectedDay,
                  onDaySelected: widget.cubit.setDay,
                  dates: week.dates,
                  marks: marks,
                  onOpenCell: _opener(week),
                  students: {
                    for (final c in state.classes)
                      if (c.students > 0) c.id: c.students,
                  },
                  empty: _emptyDay(week),
                ),
        ),
        ScheduleLegend(entries: palette.legendEntries),
      ]),
    );
  }

  Widget _emptyDay(TeacherWeek week) {
    final day = widget.state.selectedDay;
    final next = week.nextLessonDay(day) ?? _comingBack(week.dateOf(day));
    return ScheduleResultsEmptyState(
      day: day,
      date: week.dateOf(day),
      ofTeacher: widget.state.teacher != null,
      nextDay: next,
      onNextDay: next == null
          ? null
          : () => unawaited(widget.cubit.openDay(next)),
    );
  }

  DateTime? _comingBack(DateTime shown) =>
      switch (widget.state.lessons?.nextDay) {
        final next? when next.isAfter(shown) => next,
        _ => null,
      };
}

class _PickTeacher extends StatelessWidget {
  const _PickTeacher();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      medallionIcon: Icons.person_search_rounded,
      label: l10n.journalPickTeacherTitle,
      description: l10n.crsTtPickTeacher,
      fullWidthCard: true,
    );
  }
}
