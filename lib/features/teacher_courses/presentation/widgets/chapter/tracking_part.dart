import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_notation_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/helpers/teacher_course_labels.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/chapter_grid.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Partie « Suivi des classes » : ce que chaque classe a fait et maîtrise.
class TrackingPart extends StatelessWidget {
  final OpenChapter open;

  /// Nul : le compte lit seulement.
  final void Function(ChapterGoal goal, ProgrammeClass classroom, bool reached)?
  onGoal;

  /// Nul : le compte n'a pas les évaluations.
  final ValueChanged<ChapterEvaluation>? onEvaluation;

  const TrackingPart({
    super.key,
    required this.open,
    required this.onGoal,
    required this.onEvaluation,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lessons = open.chapter.lessons;
    final goals = open.sheet.goals;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        _panel(
          icon: Icons.layers_outlined,
          title: l10n.crsChDoneTitle,
          hint: l10n.crsChDoneHint,
          child: lessons.isEmpty
              ? ProgrammeEmptyLine(l10n.opgLessons(0))
              : ChapterGrid(
                  lead: l10n.crsChColLesson,
                  classes: open.classes,
                  rows: [
                    for (final (i, l) in lessons.indexed)
                      '${i + 1}. ${l.title}',
                  ],
                  cell: (context, row, c, {required compact}) =>
                      _lessonCell(context, lessons[row].of(c.id), compact),
                ),
        ),
        _panel(
          icon: Icons.track_changes_rounded,
          title: l10n.crsChGoalsTitle,
          hint: l10n.crsChGoalsHint,
          child: goals.isEmpty
              ? ProgrammeEmptyLine(l10n.crsChGoalsNone)
              : ChapterGrid(
                  lead: l10n.crsChColGoal,
                  classes: open.classes,
                  rows: [for (final g in goals) g.text],
                  cell: (context, row, c, {required compact}) => _GoalBox(
                    label: l10n.crsChGoalIn(
                      goals[row].text,
                      ClassroomIdentity.inText(c.name),
                    ),
                    reached: goals[row].reachedIn.contains(c.id),
                    onChanged: onGoal == null
                        ? null
                        : (reached) => onGoal!(goals[row], c, reached),
                  ),
                ),
        ),
        _panel(
          icon: Icons.assignment_outlined,
          title: l10n.crsChEvaluationsTitle,
          hint: l10n.crsChEvaluationsHint,
          child: open.sheet.evaluations.isEmpty
              ? ProgrammeEmptyLine(l10n.chapitreEvaluationsEmpty)
              : Material(
                  type: MaterialType.transparency,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.brLg,
                    side: BorderSide(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final (i, e) in open.sheet.evaluations.indexed) ...[
                        if (i > 0)
                          const Divider(height: 1, color: AppColors.border),
                        _evaluation(context, e),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _panel({
    required IconData icon,
    required String title,
    required String hint,
    required Widget child,
  }) => ResultsPanel(
    icon: icon,
    tone: AppColors.bleuArdoise,
    toneSoft: AppColors.crsJnSoft,
    title: title,
    subtitle: hint,
    child: child,
  );

  Widget _lessonCell(BuildContext context, LessonState state, bool compact) {
    final l10n = AppLocalizations.of(context)!;
    final body = AppTypography.bodyMedium;
    final child = switch (state.progress) {
      LessonProgress.done => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          const Icon(
            Icons.check_rounded,
            size: AppDimensions.agendaActionIcon,
            color: AppColors.vertSavane,
          ),
          if (!compact)
            Flexible(
              child: Text(switch (state.doneOn) {
                final day? => TimetableDates.day(context, day),
                null => l10n.mcrLessonDone,
              }, style: body.copyWith(color: AppColors.vertSavane)),
            ),
        ],
      ),
      LessonProgress.ongoing => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: const BoxDecoration(
          color: AppColors.orDoux,
          borderRadius: AppRadius.brSm,
        ),
        child: Text(
          compact ? l10n.crsChHere : l10n.opgOngoing,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.bleuProfond,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      LessonProgress.untreated =>
        compact
            ? const Icon(
                Icons.block_rounded,
                size: AppDimensions.agendaActionIcon,
                color: AppColors.warningInk,
              )
            : Text(
                l10n.mcrLessonAside,
                style: body.copyWith(color: AppColors.warningInk),
              ),
      LessonProgress.coming =>
        compact
            ? const SizedBox(width: AppSpacing.lg, height: AppSpacing.lg)
            : Text(
                l10n.opgComing,
                style: body.copyWith(color: AppColors.textSecondary),
              ),
    };
    return Semantics(
      label: TeacherCourseLabels.lesson(context, state),
      excludeSemantics: true,
      child: child,
    );
  }

  Widget _evaluation(BuildContext context, ChapterEvaluation e) {
    final l10n = AppLocalizations.of(context)!;
    final room = open.classes.where((c) => c.id == e.classroomId).firstOrNull;
    final type = typeEvaluationLabel(l10n, e.type);
    final onTap = onEvaluation;
    return InkWell(
      onTap: onTap == null ? null : () => onTap(e),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            if (room != null)
              CoursClassTile(
                className: room.name,
                toneIndex: open.course.toneOf(room),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title ?? type, style: AppTypography.titleSmall),
                  Text(
                    l10n.crsChEvaluationLine(
                      type,
                      '${TimetableDates.day(context, e.date)} ${e.date.year}',
                    ),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.arrow_forward_rounded,
                size: AppDimensions.agendaActionIcon,
                color: AppColors.bleuArdoise,
              ),
          ],
        ),
      ),
    );
  }
}

/// Une case verte : la classe maîtrise l'objectif.
class _GoalBox extends StatelessWidget {
  final String label;
  final bool reached;
  final ValueChanged<bool>? onChanged;

  const _GoalBox({
    required this.label,
    required this.reached,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    checked: reached,
    enabled: onChanged != null,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: AppRadius.brMd,
        onTap: onChanged == null ? null : () => onChanged!(!reached),
        child: SizedBox.square(
          dimension: AppDimensions.minTouchTarget,
          child: Center(
            child: AnimatedContainer(
              duration: etDuration(context, AppMotion.medium),
              width: AppDimensions.crsCheck,
              height: AppDimensions.crsCheck,
              decoration: BoxDecoration(
                color: reached ? AppColors.vertSavane : AppColors.surfaceRaised,
                borderRadius: AppRadius.brSm,
                border: Border.all(
                  color: reached
                      ? AppColors.vertSavane
                      : AppColors.borderStrong,
                ),
              ),
              child: reached
                  ? const Icon(
                      Icons.check_rounded,
                      size: AppDimensions.agendaActionIcon,
                      color: AppColors.textOnDark,
                    )
                  : null,
            ),
          ),
        ),
      ),
    ),
  );
}
