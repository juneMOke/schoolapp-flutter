import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_cell.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_class_palette.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/class_week_builder.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/conflict_messages.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/draft_conflicts.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/shown_week.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/class_day_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_week_grid.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La semaine publiée en grille, ou une de ses journées en liste.
class PublishedWeek extends StatelessWidget {
  final ClassTimetableView view;
  final ClassTimetableMode mode;
  final ShownWeek week;
  final Set<String>? linked;
  final String? domain;
  final ValueChanged<Set<String>?> onLink;
  final ValueChanged<Weekday> onDay;
  final ValueChanged<TimetableCell> onOpen;

  const PublishedWeek({
    super.key,
    required this.view,
    required this.mode,
    required this.week,
    required this.linked,
    required this.domain,
    required this.onLink,
    required this.onDay,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final timetable = ClassWeekBuilder.build(view, view.published);
    final palette = ScheduleClassPalette.byCourse(
      ClassWeekBuilder.courseVisuals(view),
    );
    final marks = ScheduleGridMarks(
      closedDays: week.closedDays,
      currentSessionId: week.now?.current?.id,
      clockMinute: week.clockMinute,
      linkedCoursIds: linked,
      visibleCoursIds: domain == null
          ? null
          : {
              for (final c in view.programme)
                if (c.domainId == domain) c.coursId,
            },
      onHoverCours: (id) => onLink(id == null ? null : {id}),
      alerts: {
        for (final MapEntry(:key, :value) in DraftConflicts.published(
          view,
        ).entries)
          key: l10n.conflictWith(value),
      },
    );
    if (mode == ClassTimetableMode.week) {
      return Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.agdTtGridLabel,
        child: ScheduleWeekGrid(
          timetable: timetable,
          palette: palette,
          today: week.today,
          keepSaturday: true,
          marks: marks,
          look: ScheduleGridLook.classTimetable,
          dates: week.dates,
          onOpenCell: onOpen,
        ),
      );
    }
    return ClassDayView(
      timetable: timetable,
      palette: palette,
      today: week.today,
      selectedDay: week.selectedDay,
      onDaySelected: onDay,
      marks: marks,
      dates: week.dates,
      domains: ClassWeekBuilder.domainLabels(view, l10n),
      onOpenCell: onOpen,
    );
  }
}
