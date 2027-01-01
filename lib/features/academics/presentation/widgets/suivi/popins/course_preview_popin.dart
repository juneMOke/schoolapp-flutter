import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_state.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'aperçu d'un cours : sa prochaine évaluation, les notes de la période en
/// cours, ce qui reste à faire. Les flèches passent au cours suivant.
class CoursePreviewPopin extends StatefulWidget {
  final List<CourseTracking> courses;
  final int index;
  final DateTime today;
  final ValueChanged<CourseTracking> onOpen;

  /// L'œil d'une évaluation, dans la liste du cours.
  final void Function(List<CourseEvaluation> items, int index) onPreview;

  const CoursePreviewPopin({
    super.key,
    required this.courses,
    required this.index,
    required this.today,
    required this.onOpen,
    required this.onPreview,
  });

  @override
  State<CoursePreviewPopin> createState() => _CoursePreviewPopinState();
}

class _CoursePreviewPopinState extends State<CoursePreviewPopin> {
  late int _index = widget.index;

  DateTime get _today => widget.today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final course = widget.courses[_index];
    final todo = course.todoOn(_today);
    final next = course.nextOn(_today);
    final period = course.currentOn(_today);
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: CoursClassTile(
        className: course.className,
        toneIndex: course.toneIndex,
        size: AppDimensions.crsTileHero,
      ),
      overtitle: SuiviLabels.classRoom(l10n, course),
      title: course.branche,
      head: [
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (todo > 0) TodoPill(count: todo),
            CoursHeroMeta(
              Icons.people_outline_rounded,
              l10n.crsTtStudents(course.students),
            ),
            CoursHeroMeta(
              Icons.assignment_outlined,
              l10n.crsEvEvaluations(course.evaluations.length),
            ),
          ],
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (next != null) _next(context, next),
          if (period != null && !period.isExam) _period(l10n, period),
          _todo(context, l10n, course),
        ],
      ),
      foot: PopinPager(
        index: _index,
        count: widget.courses.length,
        onIndex: (i) => setState(() => _index = i),
        label: l10n.crsEvOpenAll,
        onOpen: () {
          Navigator.of(context).pop();
          widget.onOpen(course);
        },
      ),
    );
  }

  Widget _next(BuildContext context, TrackedEvaluation next) => PopinNotice(
    child: Row(
      children: [
        Container(
          width: AppDimensions.crsTile,
          height: AppDimensions.crsTile,
          decoration: const BoxDecoration(
            color: AppColors.orDoux,
            borderRadius: AppRadius.brMd,
          ),
          child: const Icon(
            Icons.event_outlined,
            color: AppColors.bleuProfond,
            size: AppDimensions.crsCountBadge,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                SuiviLabels.when(context, next, _today),
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.warningInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                SuiviLabels.title(context, next),
                style: AppTypography.agendaHeroYear.copyWith(
                  color: AppColors.bleuProfond,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _period(AppLocalizations l10n, CoursePeriod period) => KubaPopinCard(
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Text(
                l10n.crsEvPeriodMarksOf(SuiviLabels.period(l10n, period)),
                style: AppTypography.titleSmall,
              ),
              MarksGauge(
                entered: period.enteredOn(_today),
                expected: period.expectedOn(_today),
                wide: true,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: AppSpacing.xs,
          children: [
            PercentPill(percent: period.average),
            Text(
              l10n.crsEvClassAverageLower,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  /// L'état à droite s'il y a la place, sous le titre au téléphone.
  Widget _todoRow(AppLocalizations l10n, List<CourseEvaluation> items, int i) =>
      LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= AppBreakpoints.classCourseRowMin;
          final eval = items[i].eval;
          final title = SuiviLabels.title(context, eval);
          final pills = EvaluationStagePills(
            eval: eval,
            today: _today,
            timed: false,
          );
          return Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: SuiviLead(
                  tile: EvaluationTypeTile(type: eval.type),
                  title: title,
                  subtitle: SuiviLabels.date(context, eval.date),
                  pills: wide ? null : pills,
                ),
              ),
              if (wide) pills,
              EteeloRowEyeButton(
                tooltip: l10n.crsEvSee(title),
                onPressed: () => widget.onPreview(items, i),
              ),
            ],
          );
        },
      );

  Widget _todo(
    BuildContext context,
    AppLocalizations l10n,
    CourseTracking course,
  ) {
    List<CourseEvaluation> pick(bool Function(TrackedEvaluation) keep) => [
      for (final e in course.evaluations)
        if (keep(e)) (course: course, eval: e),
    ]..sort((a, b) => a.eval.date.compareTo(b.eval.date));
    final items = [
      ...pick((e) => e.isTodoOn(_today)),
      ...pick((e) => e.isComingOn(_today)),
    ];
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          PopinCardTitle(
            icon: Icons.assignment_outlined,
            title: l10n.crsEvTodoAndComing,
          ),
          if (items.isEmpty)
            Text(
              l10n.crsEvNothingTodo,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          for (var i = 0; i < items.length; i++) _todoRow(l10n, items, i),
        ],
      ),
    );
  }
}
