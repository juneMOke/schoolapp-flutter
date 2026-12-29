import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/course_domain_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_time_format.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_weekday_labels.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/draft_conflicts.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_marks.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/slot_option.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le choix fait sur un créneau : un cours à poser, ou libérer
/// (`course == null`).
class SlotChoice {
  final TimetableCourse? course;

  const SlotChoice(this.course);
}

/// Le créneau d'un brouillon : une option par cours du programme. Un cours en
/// conflit est bloqué, sa raison dite ; les autres disent ce qu'il leur reste à
/// placer. « Libérer le créneau » s'il est occupé.
class SlotPopin extends StatelessWidget {
  final ClassTimetableView view;
  final Weekday day;
  final TimeSlot slot;
  final String? currentCoursId;

  const SlotPopin({
    super.key,
    required this.view,
    required this.day,
    required this.slot,
    required this.currentCoursId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final placed = <String, int>{};
    for (final c in view.draft) {
      if (c.coursId case final id?) placed[id] = (placed[id] ?? 0) + 1;
    }
    // Pourquoi la case est rouge : au doigt, l'infobulle ne se voit pas.
    final alerts = TimetableMarks.draftAlerts(view, l10n);
    final alert = [
      for (final c in view.draft)
        if (c.day == day && c.slotId == slot.id) ?alerts[c.id],
    ].firstOrNull;
    return KubaPopin(
      width: AppDimensions.agdTtPopinWidth,
      overtitle:
          '${view.classroom.name} · ${ScheduleWeekdayLabels.long(l10n, day)}'
              .toUpperCase(),
      title: l10n.classTimetableSlotTitle(
        ScheduleTimeFormat.hourMinute(slot.startTime),
        ScheduleTimeFormat.hourMinute(slot.endTime),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(
            l10n.agdTtSlotHelp,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (alert != null) TimetableFinding.blocking(alert),
          // Un cours prévu à 0 h n'est pas à placer.
          for (final course in view.programme)
            if (course.weeklyHours != 0)
              SlotOption(
                course: course,
                tone: CourseDomainTones.forDomain(
                  course.domainId,
                  view.domainOrder,
                ).ink,
                current: course.coursId == currentCoursId,
                blocking: course.coursId == currentCoursId
                    ? null
                    : DraftConflicts.blocking(view, course, day, slot),
                placed: placed[course.coursId] ?? 0,
                onChosen: () => Navigator.of(context).pop(SlotChoice(course)),
              ),
        ],
      ),
      actions: [
        if (currentCoursId != null)
          KubaButton(
            label: l10n.classTimetableSlotFree,
            icon: Icons.remove_circle_outline_rounded,
            tone: KubaButtonTone.outline,
            onPressed: () => Navigator.of(context).pop(const SlotChoice(null)),
          ),
      ],
    );
  }
}
