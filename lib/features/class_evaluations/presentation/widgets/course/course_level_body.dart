import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/course_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/course/course_students.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/course/course_trend.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/course/evaluation_rows.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet choisi d'un cours. L'élève suivi sur la courbe se choisit aussi
/// depuis la liste des élèves.
class CourseLevelBody extends StatelessWidget {
  final CourseEvaluations data;
  final CourseTab tab;
  final String? followedId;
  final ClassEvaluationsCubit cubit;
  final DateTime today;

  const CourseLevelBody({
    super.key,
    required this.data,
    required this.tab,
    required this.followedId,
    required this.cubit,
    required this.today,
  });

  void _open(String evaluationId) =>
      cubit.openEvaluation(evaluationId, courseId: data.courseId);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (tab) {
      CourseTab.evaluations => _periods(l10n),
      CourseTab.trend => _panel(
        Icons.show_chart_rounded,
        l10n.oevTrendTitle,
        l10n.oevTrendHint,
        CourseTrend(
          data: data,
          studentId: followedId,
          onStudent: cubit.followStudent,
          onOpen: _open,
          today: today,
        ),
      ),
      CourseTab.students => _panel(
        Icons.people_outline_rounded,
        l10n.oevStudentsTab,
        l10n.oevInDifficultyHint,
        CourseStudents(
          data: data,
          onFollow: (id) => cubit
            ..followStudent(id)
            ..showCourseTab(CourseTab.trend),
        ),
      ),
    };
  }

  Widget _periods(AppLocalizations l10n) {
    final periods = [
      for (final p in data.periods)
        if (p.evaluations.isNotEmpty || p.current) p,
    ];
    if (periods.every((p) => p.evaluations.isEmpty)) {
      return EteeloEmptyResult(
        label: l10n.crsEvNoneTitle,
        description: l10n.oevNoneInCourse,
        medallionIcon: Icons.assignment_outlined,
        fullWidthCard: true,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        for (final p in periods)
          _panel(
            p.exam ? Icons.school_outlined : Icons.assignment_outlined,
            p.label,
            p.closed
                ? l10n.oevClosed
                : p.current
                ? l10n.oevCurrent
                : null,
            p.evaluations.isEmpty
                ? ProgrammeEmptyLine(l10n.crsEvPeriodEmpty)
                : EvaluationRows(
                    lines: p.evaluations,
                    students: data.classroom.students,
                    today: today,
                    onOpen: _open,
                  ),
          ),
      ],
    );
  }

  static Widget _panel(
    IconData icon,
    String title,
    String? subtitle,
    Widget child,
  ) => ResultsPanel(
    icon: icon,
    tone: AppColors.bleuArdoise,
    toneSoft: AppColors.bleuArdoiseSoft,
    title: title,
    subtitle: subtitle,
    child: child,
  );
}
