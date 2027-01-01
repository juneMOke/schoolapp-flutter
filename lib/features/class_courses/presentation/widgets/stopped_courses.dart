import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/presentation/helpers/class_course_labels.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/class_course_cells.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cours arrêtés de la classe : on les ouvre, on peut les reprendre.
class StoppedCourses extends StatelessWidget {
  final List<ClassCourse> courses;
  final String? savedId;
  final ValueChanged<ClassCourse> onOpen;

  const StoppedCourses({
    super.key,
    required this.courses,
    required this.savedId,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsPanel(
      icon: Icons.block_rounded,
      tone: AppColors.textSecondary,
      toneSoft: AppColors.opgLockedBadge,
      title: l10n.occStoppedTitle,
      subtitle: l10n.occStoppedHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          for (final c in courses)
            EtFlash(
              key: ValueKey(c.id),
              flashId: savedId == c.id ? c.version : null,
              borderRadius: AppRadius.brLg,
              child: _row(context, l10n, c),
            ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n,
    ClassCourse course,
  ) => Material(
    color: AppColors.surfaceRaised,
    shape: const RoundedRectangleBorder(
      borderRadius: AppRadius.brLg,
      side: BorderSide(color: AppColors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => onOpen(course),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            const ProgrammeTile(
              color: AppColors.textMutedAa,
              size: AppDimensions.crsTile,
            ),
            Expanded(
              child: CourseTwoLines(
                course.branch,
                [
                  ?ClassCourseLabels.stopped(context, course),
                  l10n.occKept(course.evaluations),
                ].join(' · '),
              ),
            ),
            CourseIconAction(
              icon: Icons.visibility_outlined,
              tooltip: l10n.occViewOne(course.branch),
              filled: true,
              onPressed: () => onOpen(course),
            ),
          ],
        ),
      ),
    ),
  );
}
