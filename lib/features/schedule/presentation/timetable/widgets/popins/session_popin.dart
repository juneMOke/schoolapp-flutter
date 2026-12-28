import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/course_domain_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/services/teacher_elsewhere.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_weekday_labels.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/room_label.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/teacher_short_name.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/edged_panel.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/session_popin_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une séance publiée : l'horaire, l'enseignant, la salle, le volume, puis
/// toutes les séances du cours dans la semaine — en toucher une l'affiche sans
/// fermer — et les autres classes de l'enseignant.
class SessionPopin extends StatefulWidget {
  final ClassTimetableView view;
  final ClassTimetableCell cell;

  /// La séance du créneau en cours, pour « En cours ».
  final String? currentId;

  const SessionPopin({
    super.key,
    required this.view,
    required this.cell,
    this.currentId,
  });

  @override
  State<SessionPopin> createState() => _SessionPopinState();
}

class _SessionPopinState extends State<SessionPopin> {
  late ClassTimetableCell _cell = widget.cell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final view = widget.view;
    final cell = _cell;
    final course = view.programme
        .where((c) => c.coursId == cell.coursId)
        .firstOrNull;
    final tone = CourseDomainTones.forDomain(
      course?.domainId,
      view.domainOrder,
    );
    final siblings =
        [
          for (final c in view.published)
            if (c.coursId == cell.coursId) c,
        ]..sort(
          (a, b) => a.day != b.day
              ? a.day.index.compareTo(b.day.index)
              : a.range.startMinute.compareTo(b.range.startMinute),
        );
    final planned = course?.weeklyHours;
    final teacher = cell.teacherLabel?.trim() ?? '';
    final elsewhere = TeacherElsewhere.of(cell.teacherId, view.bookings);
    return KubaPopin(
      width: AppDimensions.agdTtPopinWidth,
      overtitle:
          '${view.classroom.name} · ${ScheduleWeekdayLabels.long(l10n, cell.day)}'
              .toUpperCase(),
      title: cell.subjectLabel ?? course?.branchLabel ?? '',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EdgedPanel(
            tone: tone.ink,
            radius: AppRadius.brLg,
            edge: AppDimensions.agdTtEdge,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  CourseIconTile(tone: tone.ink),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          TimetableDates.range(cell.range),
                          style: AppTypography.titleSmall.copyWith(
                            color: AppColors.bleuProfond,
                          ),
                        ),
                        Text(
                          [
                            l10n.classTimetableSessionLength(
                              cell.range.endMinute - cell.range.startMinute,
                            ),
                            ?course?.domainLabel,
                          ].join(' · '),
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (cell.id == widget.currentId)
                    TimetableBadge(
                      label: l10n.classTimetableNow,
                      ink: AppColors.textOnDark,
                      background: AppColors.terreCuite,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SessionFacts(
            facts: [
              // Un cours sans enseignant n'invente aucun nom.
              (
                Icons.person_outline,
                l10n.classTimetableSessionTeacher,
                teacher.isEmpty ? '—' : teacher,
              ),
              (
                Icons.place_outlined,
                l10n.classTimetableSessionRoom,
                switch (roomLabel(l10n, view.classroom.room)) {
                  '' => '—',
                  final room => room,
                },
              ),
              (
                Icons.schedule_outlined,
                l10n.classTimetableSessionVolume,
                planned == null
                    ? l10n.classTimetableHoursPlaced(siblings.length)
                    : l10n.agdTtHoursOf(siblings.length, planned),
              ),
              (
                Icons.groups_outlined,
                l10n.classTimetableSessionClass,
                view.classroom.name,
              ),
            ],
          ),
          SessionSection(
            title: l10n.classTimetableSessionWeek,
            children: [
              for (final s in siblings)
                SessionTimeChip(
                  label:
                      '${ScheduleWeekdayLabels.short(l10n, s.day)} '
                      '${TimetableDates.clock(s.range.startMinute)}',
                  spoken:
                      '${ScheduleWeekdayLabels.long(l10n, s.day)} '
                      '${TimetableDates.clock(s.range.startMinute)}',
                  tone: tone.ink,
                  selected: s.id == cell.id,
                  onTap: () => setState(() => _cell = s),
                ),
            ],
          ),
          if (elsewhere.isNotEmpty)
            SessionSection(
              title: l10n.agdTtTeachesIn(teacherShortName(teacher)),
              children: [
                for (final e in elsewhere)
                  TimetableBadge(
                    label: l10n.agdTtClassHours(e.classroomLabel, e.hours),
                    ink: AppColors.bleuProfond,
                    background: AppColors.agendaRail,
                  ),
              ],
            ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.classTimetableSessionClose,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
