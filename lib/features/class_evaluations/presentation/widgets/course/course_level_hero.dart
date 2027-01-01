import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/writes/direction_gestures.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/evaluation_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'un cours ouvert et ses trois onglets.
class CourseLevelHero extends StatelessWidget {
  final ClassEvaluationsState state;
  final ClassEvaluationsCubit cubit;

  final DirectionGestures? gestures;

  const CourseLevelHero({
    super.key,
    required this.state,
    required this.cubit,
    this.gestures,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = state.courseLevel.data;
    final classroom = data?.classroom.name ?? state.classroom?.name ?? '';
    return CoursHero(
      back: (l10n.oevBackToClass(classroom), cubit.back),
      eyebrow: data?.teacher == null
          ? classroom
          : l10n.crsEvClassRoom(classroom, data!.teacher!.name),
      title: data?.branch ?? l10n.subMenuClassEvaluations,
      leading: data == null
          ? null
          : const ProgrammeTile(
              color: AppColors.terreCuite,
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
          if (data.flagged > 0)
            CoursHeroMeta(Icons.flag_outlined, l10n.oevFlagged(data.flagged)),
          if (data.stopped)
            CoursHeroMeta(Icons.block_rounded, l10n.crsEvStoppedShort),
        ],
      ],
      action: gestures == null || data == null || data.stopped
          ? null
          : DirectionButton(
              label: l10n.crsEvNew,
              icon: Icons.add_rounded,
              onPressed: (context) => gestures!.create(context, data.courseId),
            ),
      blocks: [
        if (data != null)
          HeroTabs<CourseTab>(
            selected: state.courseTab,
            onSelected: cubit.showCourseTab,
            tabs: [
              (CourseTab.evaluations, l10n.subMenuClassEvaluations),
              (CourseTab.trend, l10n.oevTrend),
              (CourseTab.students, l10n.oevStudentsTab),
            ],
          ),
      ],
    );
  }
}
