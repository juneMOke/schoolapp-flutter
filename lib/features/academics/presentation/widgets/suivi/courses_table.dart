import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Mes cours » : la prochaine évaluation, les notes et la moyenne de la
/// période en cours.
class CoursesTable extends StatelessWidget {
  final List<CourseTracking> courses;
  final DateTime today;
  final ValueChanged<CourseTracking> onOpen;
  final ValueChanged<CourseTracking> onPreview;

  const CoursesTable({
    super.key,
    required this.courses,
    required this.today,
    required this.onOpen,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SuiviTable(
      minWidth: AppDimensions.crsCoursesTableMin,
      widths: const [
        null,
        AppDimensions.crsColNext,
        AppDimensions.crsColMarks,
        AppDimensions.crsColScale,
        AppDimensions.crsColCourseActions,
      ],
      headers: [
        l10n.crsEvColCourse,
        l10n.crsEvColNext,
        l10n.crsEvColPeriodMarks,
        l10n.crsEvColAverage,
        l10n.crsEvColActions,
      ],
      count: courses.length,
      onOpen: (i) => onOpen(courses[i]),
      cells: (context, i) {
        final course = courses[i];
        return [
          _lead(l10n, course),
          _next(context, l10n, course),
          _marks(course),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _average(course),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: AppSpacing.xs,
            children: [
              Flexible(child: _open(l10n, course)),
              _eye(l10n, course),
            ],
          ),
        ];
      },
      card: (context, i) {
        final course = courses[i];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            _lead(l10n, course),
            _next(context, l10n, course),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: _marks(course)),
                const SizedBox(width: AppSpacing.md),
                _average(course),
              ],
            ),
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(child: _open(l10n, course)),
                _eye(l10n, course),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _lead(AppLocalizations l10n, CourseTracking course) {
    final todo = course.todoOn(today);
    return SuiviLead(
      tile: CoursClassTile(
        className: course.className,
        toneIndex: course.toneIndex,
      ),
      title: course.branche,
      subtitle: l10n.crsEvClassAndCount(
        course.className,
        l10n.crsEvEvaluations(course.evaluations.length),
      ),
      pills: todo == 0 ? null : TodoPill(count: todo),
    );
  }

  Widget _next(
    BuildContext context,
    AppLocalizations l10n,
    CourseTracking course,
  ) {
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    if (course.stopped) return Text(l10n.crsEvStoppedShort, style: muted);
    final next = course.nextOn(today);
    if (next == null) return Text(l10n.crsEvNoNext, style: muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs / 2,
      children: [
        Text(
          SuiviLabels.title(context, next),
          style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w600),
        ),
        Text(SuiviLabels.when(context, next, today), style: muted),
      ],
    );
  }

  Widget _marks(CourseTracking course) {
    final period = course.currentOn(today);
    return MarksGauge(
      entered: period?.enteredOn(today) ?? 0,
      expected: period?.expectedOn(today) ?? 0,
    );
  }

  Widget _average(CourseTracking course) =>
      PercentPill(percent: course.currentOn(today)?.average);

  Widget _open(AppLocalizations l10n, CourseTracking course) => KubaButton(
    label: l10n.crsEvOpenEvaluations,
    icon: Icons.assignment_outlined,
    tone: KubaButtonTone.secondary,
    squared: true,
    dense: true,
    onPressed: () => onOpen(course),
  );

  Widget _eye(AppLocalizations l10n, CourseTracking course) =>
      EteeloRowEyeButton(
        tooltip: l10n.crsEvSee(SuiviLabels.course(l10n, course)),
        onPressed: () => onPreview(course),
      );
}
