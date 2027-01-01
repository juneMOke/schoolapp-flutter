import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_cubit.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/course_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/courses_table.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluations_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluations_table.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/period_panel.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/course_preview_popin.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/evaluation_preview_popin.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/student_marks_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Mes évaluations, chargée : les trois listes, ou le cours ouvert.
class EvaluationsBoard extends StatelessWidget {
  final EvaluationsState state;
  final EvaluationsCubit cubit;
  final SujetReader readSujet;

  /// Crée une évaluation pour ce cours ; nul : le compte ne peut pas.
  final ValueChanged<CourseTracking>? onCreate;

  const EvaluationsBoard({
    super.key,
    required this.state,
    required this.cubit,
    required this.readSujet,
    required this.onCreate,
  });

  void _open(CourseEvaluation item) => cubit.openEvaluation(item.eval.id);

  void _preview(BuildContext context, List<CourseEvaluation> items, int index) {
    showKubaPopin<void>(
      context,
      EvaluationPreviewPopin(
        items: items,
        index: index,
        today: state.today,
        readSujet: readSujet,
        onOpen: _open,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final course = state.course;
    return course == null ? _lists(context) : _course(context, course);
  }

  Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: children,
  );

  Widget _lists(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hero = EvaluationsHero(state: state, onList: cubit.showList);
    if (state.courses.isEmpty) {
      return _column([
        hero,
        EteeloEmptyResult(
          label: l10n.crsEvNoCourseTitle,
          description: l10n.crsEvNoCourseHint,
          medallionIcon: Icons.menu_book_outlined,
          fullWidthCard: true,
        ),
      ]);
    }
    return _column([
      hero,
      EtStepSwitcher(
        stepKey: state.list,
        forward: true,
        child: switch (state.list) {
          EvaluationsList.courses => _panel(
            icon: Icons.menu_book_outlined,
            title: l10n.crsEvMyCourses,
            hint: l10n.crsEvMyCoursesHint,
            child: CoursesTable(
              courses: state.courses,
              today: state.today,
              onOpen: (c) => cubit.openCourse(c.coursId),
              onPreview: (c) => showKubaPopin<void>(
                context,
                CoursePreviewPopin(
                  courses: state.courses,
                  index: state.courses.indexOf(c),
                  today: state.today,
                  onOpen: (c) => cubit.openCourse(c.coursId),
                  onPreview: (items, i) => _preview(context, items, i),
                ),
              ),
            ),
          ),
          EvaluationsList.todo => _panel(
            icon: Icons.edit_outlined,
            title: l10n.crsEvTodo,
            hint: l10n.crsEvTodoHint,
            child: _evaluations(context, state.todo, l10n.crsEvTodoEmpty),
          ),
          EvaluationsList.coming => _panel(
            icon: Icons.calendar_today_outlined,
            title: l10n.crsEvComing,
            hint: l10n.crsEvComingHint,
            child: _evaluations(context, state.coming, l10n.crsEvComingEmpty),
          ),
        },
      ),
    ]);
  }

  Widget _panel({
    required IconData icon,
    required String title,
    required String hint,
    required Widget child,
  }) => ResultsPanel(
    icon: icon,
    tone: AppColors.bleuArdoise,
    toneSoft: AppColors.bleuArdoiseSoft,
    title: title,
    subtitle: hint,
    child: child,
  );

  Widget _evaluations(
    BuildContext context,
    List<CourseEvaluation> items,
    String empty,
  ) => items.isEmpty
      ? Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Text(
            empty,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        )
      : EvaluationsTable(
          items: items,
          today: state.today,
          onOpen: _open,
          onPreview: (i) => _preview(context, items, i),
        );

  Widget _course(BuildContext context, CourseTracking course) {
    final l10n = AppLocalizations.of(context)!;
    final period = state.period;
    final create = onCreate == null || course.stopped
        ? null
        : () => onCreate!(course);
    return _column([
      CourseHero(
        course: course,
        period: period,
        today: state.today,
        onBack: cubit.closeCourse,
        onPeriod: cubit.showPeriod,
        onCreate: create,
      ),
      if (course.stopped) EteeloNotice.warning(l10n.crsEvStopped),
      if (course.evaluations.isEmpty)
        EteeloEmptyResult(
          label: l10n.crsEvNoneTitle,
          description: l10n.crsEvNoneHint,
          medallionIcon: Icons.assignment_outlined,
          fullWidthCard: true,
          primaryAction: create == null
              ? null
              : KubaButton(
                  label: l10n.crsEvCreate,
                  icon: Icons.add_rounded,
                  onPressed: create,
                ),
        )
      else if (period != null)
        EtStepSwitcher(
          stepKey: (period.id, period.isExam),
          forward: true,
          child: PeriodPanel(
            course: course,
            period: period,
            today: state.today,
            onOpen: _open,
            onPreview: (i) => _preview(context, [
              for (final e in period.evaluations) (course: course, eval: e),
            ], i),
            onStudentMarks: () => showKubaPopin<void>(
              context,
              StudentMarksPopin(
                course: course,
                period: period,
                today: state.today,
              ),
            ),
            onCreate: create,
          ),
        ),
    ]);
  }
}
