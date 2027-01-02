import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/evaluation_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cours de la classe, dans l'ordre du serveur : à surveiller d'abord.
class CoursesFollowUp extends StatelessWidget {
  final List<CourseFollowUp> courses;
  final ValueChanged<int> onPreview;
  final ValueChanged<String> onOpen;

  const CoursesFollowUp({
    super.key,
    required this.courses,
    required this.onPreview,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SuiviTable(
      widths: const [
        null,
        AppDimensions.crsColMarks,
        AppDimensions.crsColAverage,
        AppDimensions.crsColActions,
        AppDimensions.crsColCourseActions,
      ],
      headers: [
        l10n.crsEvColCourse,
        l10n.oevColGraded,
        l10n.crsEvColAverage,
        l10n.oevColFlagged,
        l10n.crsEvColActions,
      ],
      count: courses.length,
      onOpen: onPreview,
      cells: (context, i) => [
        _lead(l10n, courses[i]),
        _graded(l10n, courses[i]),
        AverageCell(average: courses[i].average, delta: courses[i].delta),
        _flagged(l10n, courses[i]),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: AppSpacing.xs,
          children: [
            Flexible(child: _open(l10n, courses[i])),
            _eye(l10n, i),
          ],
        ),
      ],
      card: (context, i) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          _lead(l10n, courses[i]),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Expanded(child: _graded(l10n, courses[i])),
              AverageCell(average: courses[i].average, delta: courses[i].delta),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _flagged(l10n, courses[i]),
          ),
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(child: _open(l10n, courses[i])),
              _eye(l10n, i),
            ],
          ),
        ],
      ),
    );
  }

  Widget _lead(AppLocalizations l10n, CourseFollowUp course) => SuiviLead(
    tile: ProgrammeTile(
      color: course.stopped ? AppColors.textMutedAa : AppColors.terreCuite,
    ),
    title: course.branch,
    subtitle: course.teacher?.name ?? l10n.oevNoTeacher,
  );

  Widget _graded(AppLocalizations l10n, CourseFollowUp course) =>
      course.total == 0
      ? MutedLine(l10n.crsEvNoneTitle)
      : EvaluationsGauge(graded: course.graded, total: course.total);

  Widget _flagged(AppLocalizations l10n, CourseFollowUp course) =>
      course.stopped
      ? EteeloTonePill(
          icon: Icons.block_rounded,
          label: l10n.crsEvStoppedShort,
          ink: AppColors.textSecondary,
          soft: AppColors.crsNeutralSoft,
        )
      : FlaggedPill(count: course.flagged);

  Widget _open(AppLocalizations l10n, CourseFollowUp course) => KubaButton(
    label: l10n.oevOpen,
    icon: Icons.assignment_outlined,
    tone: KubaButtonTone.secondary,
    squared: true,
    dense: true,
    onPressed: () => onOpen(course.id),
  );

  Widget _eye(AppLocalizations l10n, int i) => EteeloRowEyeButton(
    tooltip: l10n.crsEvSee(courses[i].branch),
    onPressed: () => onPreview(i),
  );
}
