import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_figures.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/classroom_choice.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de la classe : ses chiffres, le choix de classe, les tuiles.
class ClassroomHero extends StatelessWidget {
  final ClassEvaluationsState state;
  final ClassEvaluationsCubit cubit;
  final DateTime today;

  const ClassroomHero({
    super.key,
    required this.state,
    required this.cubit,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = state.classroomLevel.data;
    final name = state.classroom?.name;
    final classes = state.classes ?? const <TimetableClassOption>[];
    return CoursHero(
      eyebrow: l10n.oevEyebrow,
      title: name ?? l10n.subMenuClassEvaluations,
      leading: name == null
          ? null
          : ProgrammeTile(
              color: AppColors.bleuArdoise,
              text: name,
              size: AppDimensions.crsTileHero,
            ),
      meta: [
        if (data != null) ...[
          if (data.average case final average?)
            CoursHeroMeta(
              Icons.show_chart_rounded,
              l10n.crsEvAverageMeta(ClassEvaluationLabels.percent(average)),
            ),
          CoursHeroMeta(
            Icons.assignment_outlined,
            l10n.oevGraded(data.graded, data.total),
          ),
          CoursHeroMeta(
            Icons.people_outline_rounded,
            l10n.crsTtStudents(data.students),
          ),
          if (data.periodLabel case final period?)
            CoursHeroMeta(Icons.date_range_rounded, period),
        ],
      ],
      blocks: [
        if (classes.length > 1)
          ClassroomChoice(
            classes: classes,
            selected: state.classroom,
            onSelected: cubit.selectClass,
          ),
        if (data != null && data.students > 0) _figures(l10n, data),
      ],
    );
  }

  Widget _figures(AppLocalizations l10n, ClassEvaluations data) {
    final next = data.upcoming.firstOrNull?.evaluation.date;
    return CoursHeroFigures<ClassView>(
      semanticsLabel: l10n.crsEvListsSemantics,
      selected: state.view,
      onSelected: cubit.showView,
      pairs: true,
      figures: [
        (
          value: ClassView.courses,
          icon: Icons.menu_book_outlined,
          label: l10n.crsEvByCourse,
          count: data.courses.length,
          detail: null,
        ),
        (
          value: ClassView.students,
          icon: Icons.flag_outlined,
          label: l10n.oevInDifficulty,
          count: data.inDifficulty.length,
          detail: null,
        ),
        (
          value: ClassView.upcoming,
          icon: Icons.calendar_today_outlined,
          label: l10n.crsEvComing,
          count: data.upcoming.length,
          detail: next == null
              ? null
              : l10n.crsEvComingDetail(
                  ClassEvaluationLabels.daysFrom(today, next),
                ),
        ),
      ],
    );
  }
}
