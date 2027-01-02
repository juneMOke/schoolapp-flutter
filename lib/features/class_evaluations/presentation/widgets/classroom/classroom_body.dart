import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/classroom/course_follow_up_popin.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/classroom/courses_follow_up.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/classroom/student_follow_up_popin.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/classroom/students_in_difficulty.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/classroom/upcoming_evaluations.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste que montre la tuile choisie, et ses aperçus.
class ClassroomBody extends StatelessWidget {
  final ClassEvaluations data;
  final ClassView view;
  final ClassEvaluationsCubit cubit;
  final DateTime today;

  const ClassroomBody({
    super.key,
    required this.data,
    required this.view,
    required this.cubit,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (data.students == 0) {
      return _empty(l10n.oevNoStudentTitle, l10n.oevNoStudentHint);
    }
    if (data.total == 0 && data.upcoming.isEmpty) {
      return _empty(l10n.crsEvNoneTitle, l10n.oevNoneHint);
    }
    final (icon, title, hint, child) = switch (view) {
      ClassView.courses => (
        Icons.menu_book_outlined,
        l10n.oevCoursesTitle(data.name),
        l10n.oevCoursesHint,
        CoursesFollowUp(
          courses: data.courses,
          onOpen: cubit.openCourse,
          onPreview: (i) => showKubaPopin<void>(
            context,
            CourseFollowUpPopin(
              data: data,
              index: i,
              today: today,
              onOpen: cubit.openCourse,
            ),
          ),
        ),
      ),
      ClassView.students => (
        Icons.flag_outlined,
        l10n.oevInDifficulty,
        l10n.oevInDifficultyHint,
        data.inDifficulty.isEmpty
            ? ProgrammeEmptyLine(l10n.oevNobody)
            : StudentsInDifficulty(
                students: data.inDifficulty,
                onPreview: (i) => showKubaPopin<void>(
                  context,
                  StudentFollowUpPopin(
                    data: data,
                    index: i,
                    onOpenCourse: cubit.openCourse,
                  ),
                ),
              ),
      ),
      ClassView.upcoming => (
        Icons.calendar_today_outlined,
        l10n.oevUpcomingTitle,
        l10n.oevUpcomingHint,
        data.upcoming.isEmpty
            ? ProgrammeEmptyLine(l10n.crsEvComingEmpty)
            : UpcomingEvaluations(
                items: data.upcoming,
                students: data.students,
                today: today,
                onOpen: (u) =>
                    cubit.openEvaluation(u.evaluation.id, courseId: u.courseId),
              ),
      ),
    };
    return ResultsPanel(
      icon: icon,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: title,
      subtitle: hint,
      child: child,
    );
  }

  static Widget _empty(String title, String hint) => EteeloEmptyResult(
    label: title,
    description: hint,
    medallionIcon: Icons.assignment_outlined,
    fullWidthCard: true,
  );
}
