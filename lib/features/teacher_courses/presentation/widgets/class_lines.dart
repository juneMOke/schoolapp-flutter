import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/helpers/teacher_course_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Où en sont vos classes » : une ligne par classe, sa jauge et le trait de
/// l'attendu.
class TeacherClassLines extends StatelessWidget {
  final TeacherCourse course;

  const TeacherClassLines(this.course, {super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.md,
    children: [for (final c in course.programme.classes) _line(context, c)],
  );

  Widget _line(BuildContext context, ProgrammeClass c) {
    final l10n = AppLocalizations.of(context)!;
    final progress = course.programme.summary.of(c.id);
    final shown = progress != null && !progress.idle && progress.seen != null;
    final late = progress?.late ?? false;
    final where = TeacherCourseLabels.where(l10n, course, c);
    return Semantics(
      label: [
        c.name,
        where,
        if (shown) '${progress.seen} %',
        if (shown)
          if (progress.expected case final e?) l10n.opgExpected(e),
        if (late) l10n.opgLate,
      ].join(', '),
      excludeSemantics: true,
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          CoursClassTile(
            className: c.name,
            toneIndex: course.toneOf(c),
            size: AppDimensions.mcrClassTile,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    Expanded(
                      child: Text(
                        where,
                        style: AppTypography.bodyMedium.copyWith(
                          color: shown
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (late)
                      const Icon(
                        Icons.history_rounded,
                        size: AppDimensions.crsMetaIcon,
                        color: AppColors.error,
                      ),
                    if (shown)
                      Text(
                        '${progress.seen} %',
                        style: AppTypography.labelLarge.copyWith(
                          color: late ? AppColors.error : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                if (shown)
                  ResultsGauge(
                    percent: progress.seen!.toDouble(),
                    marker: progress.expected?.toDouble(),
                    markerColor: AppColors.bleuProfond,
                    color: late ? AppColors.error : AppColors.vertSavane,
                    height: AppDimensions.crsGauge,
                    roundEnd: true,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
