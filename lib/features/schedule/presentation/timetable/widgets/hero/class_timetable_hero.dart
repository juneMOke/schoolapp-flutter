import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_metrics.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/room_label.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_trace.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/hero/class_timetable_hero_tiles.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/hero/hours_status_line.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de l'emploi du temps : la classe, sa salle et sa traçabilité ;
/// puis l'anneau des heures placées et les tuiles, dès qu'il y a des séances
/// ou un brouillon. Sans classe, il ne porte que le titre de l'écran.
class ClassTimetableHero extends StatelessWidget {
  final TimetableClassOption? classroom;

  /// `null` tant que la classe n'est pas lue.
  final ClassTimetableView? view;
  final bool draft;

  /// `null` : les autres classes sont inconnues, le contrôle est impossible.
  final int? conflicts;

  /// La tuile « Aujourd'hui », en consultation seulement.
  final TodayFacts? today;
  final DateTime Function() clock;

  const ClassTimetableHero({
    super.key,
    this.classroom,
    this.view,
    this.draft = false,
    this.conflicts = 0,
    this.today,
    this.clock = DateTime.now,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classroom = this.classroom;
    final view = this.view;
    if (classroom == null) {
      return AgendaHero(
        eyebrow: l10n.classTimetableEyebrow,
        title: l10n.agdTtTitle,
        subtitle: l10n.classTimetablePickHint,
      );
    }
    final cells = view == null
        ? const <ClassTimetableCell>[]
        : [
            for (final c in draft ? view.draft : view.published)
              if (!c.isEmpty) c,
          ];
    return AgendaHero(
      eyebrow: l10n.classTimetableEyebrow,
      title: classroom.name,
      subtitle: [
        if (classroom.room?.trim().isNotEmpty ?? false)
          roomLabel(l10n, classroom.room),
        if (view != null)
          TimetableTrace.of(context, view.header, draft: draft, now: clock()),
      ].join(' · '),
      blocks: [
        if (view != null && (draft || cells.isNotEmpty)) ...[
          HoursStatusLine(
            volumes: PlacedHours.volumes(
              plannedByCours: {
                for (final c in view.programme) c.coursId: c.weeklyHours,
              },
              placedCoursIds: [for (final c in cells) c.coursId],
            ),
            draft: draft,
          ),
          ClassTimetableHeroTiles(
            sessions: cells.length,
            teachers: {for (final c in cells) ?c.teacherId}.length,
            conflicts: conflicts,
            today: today,
          ),
        ],
      ],
    );
  }
}
