import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_notation_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_banner_stepper.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/evaluation_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'une évaluation ouverte et ses trois onglets.
class SheetHero extends StatelessWidget {
  final ClassEvaluationsState state;
  final ClassEvaluationsCubit cubit;
  final DateTime today;

  const SheetHero({
    super.key,
    required this.state,
    required this.cubit,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = state.sheetLevel.data;
    if (data == null) {
      return CoursHero(
        back: (l10n.oevBack, cubit.back),
        eyebrow: state.classroom?.name ?? '',
        title: l10n.subMenuClassEvaluations,
      );
    }
    final line = data.line;
    final minutes = data.minutes;
    return CoursHero(
      back: (
        l10n.oevBackToCourse(data.branch, data.classroom.name),
        cubit.back,
      ),
      leading: EvaluationTypeTile(
        type: line.type,
        size: AppDimensions.crsTileHero,
      ),
      eyebrow:
          '${typeEvaluationLabel(l10n, line.type)} · '
          '${l10n.crsEvCourseClass(data.branch, data.classroom.name)}',
      title: ClassEvaluationLabels.title(context, line),
      meta: [
        EvaluationStatePills(line: line, today: today),
        CoursHeroMeta(
          Icons.calendar_today_outlined,
          SuiviLabels.date(context, line.date),
        ),
        if (minutes != null)
          CoursHeroMeta(
            Icons.schedule_rounded,
            SuiviLabels.duration(l10n, minutes),
          ),
        CoursHeroMeta(
          Icons.assignment_outlined,
          ClassEvaluationLabels.scale(context, line),
        ),
        if (data.results case final results?)
          CoursHeroMeta(
            Icons.show_chart_rounded,
            l10n.crsEvAverageMeta(
              ClassEvaluationLabels.percent(results.average),
            ),
          ),
      ],
      action: data.previousId == null && data.nextId == null
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                _arrow(
                  Icons.chevron_left_rounded,
                  l10n.oevPreviousOne,
                  data.previousId,
                  data.courseId,
                ),
                _arrow(
                  Icons.chevron_right_rounded,
                  l10n.oevNextOne,
                  data.nextId,
                  data.courseId,
                ),
              ],
            ),
      blocks: [
        HeroTabs<SheetTab>(
          selected: state.shownSheetTab,
          onSelected: cubit.showSheetTab,
          tabs: [
            (SheetTab.subject, l10n.crsEvSubject),
            (SheetTab.results, l10n.oevResults),
            (SheetTab.marks, l10n.crsEvColMarks),
          ],
        ),
      ],
    );
  }

  Widget _arrow(IconData icon, String tooltip, String? id, String courseId) =>
      CoursBannerArrow(
        icon,
        tooltip,
        id == null ? null : () => cubit.openEvaluation(id, courseId: courseId),
      );
}
