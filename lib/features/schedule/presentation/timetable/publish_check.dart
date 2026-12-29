import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_metrics.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/draft_conflicts.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_marks.dart';

/// Un cours dont les heures placées ne sont pas celles prévues.
typedef VolumeLine = ({String course, int placed, int planned});

/// Ce qu'un brouillon dit au moment de publier. Un brouillon vide, un conflit,
/// un contrôle des conflits indisponible, une séance hors programme ou une case
/// refusée retiennent la publication, comme le hors ligne et un envoi en
/// attente ; un volume incomplet ne la retient pas.
class PublishCheck {
  final int sessions;
  final int teachers;
  final int conflicts;

  /// Les autres classes sont-elles connues ? Sinon, « aucun conflit » ne se dit
  /// pas.
  final bool conflictsKnown;
  final int outOfProgramme;
  final int rejected;
  final bool pending;
  final bool online;

  /// Vide tant que le volume d'un cours est inconnu.
  final List<VolumeLine> nonConforming;

  const PublishCheck._({
    required this.sessions,
    required this.teachers,
    required this.conflicts,
    required this.conflictsKnown,
    required this.outOfProgramme,
    required this.rejected,
    required this.pending,
    required this.online,
    required this.nonConforming,
  });

  factory PublishCheck.of(ClassTimetableView view, {required bool online}) {
    final placed = [
      for (final c in view.draft)
        if (!c.isEmpty) c,
    ];
    final names = {for (final c in view.programme) c.coursId: c.branchLabel};
    final volumes = PlacedHours.volumes(
      plannedByCours: {
        for (final c in view.programme) c.coursId: c.weeklyHours,
      },
      placedCoursIds: [for (final c in view.draft) c.coursId],
    );
    return PublishCheck._(
      sessions: placed.length,
      teachers: {for (final c in placed) ?c.teacherId}.length,
      conflicts: DraftConflicts.of(view).length,
      conflictsKnown: view.othersKnown,
      outOfProgramme: TimetableMarks.outOfProgramme(view).length,
      rejected: TimetableMarks.rejected(view).length,
      pending: view.hasPending,
      online: online,
      nonConforming: [
        for (final v in PlacedHours.nonConforming(volumes))
          (
            course: names[v.coursId] ?? '',
            placed: v.placed,
            planned: v.planned ?? 0,
          ),
      ],
    );
  }

  bool get blocked =>
      sessions == 0 ||
      !conflictsKnown ||
      conflicts > 0 ||
      outOfProgramme > 0 ||
      rejected > 0 ||
      pending ||
      !online;
}
