import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_cubit.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_choice.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de Mes évaluations et ses trois listes.
class EvaluationsHero extends StatelessWidget {
  final EvaluationsState state;
  final ValueChanged<EvaluationsList> onList;

  const EvaluationsHero({super.key, required this.state, required this.onList});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ready =
        state.status == EvaluationsStatus.ready && state.courses.isNotEmpty;
    final narrow = AgendaHero.isNarrow(context);
    return CoursHero(
      eyebrow: l10n.crsEvEyebrow,
      title: l10n.crsEvBack,
      meta: [
        if (ready) ...[
          CoursHeroMeta(
            Icons.menu_book_outlined,
            l10n.crsEvCourses(state.courses.length),
          ),
          CoursHeroMeta(
            Icons.assignment_outlined,
            l10n.crsEvEvaluations(state.evaluationCount),
          ),
        ],
      ],
      blocks: [
        if (ready)
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.crsEvListsSemantics,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md - 2,
                children: [
                  for (final list in EvaluationsList.values)
                    Expanded(child: _tile(l10n, list, narrow)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _tile(AppLocalizations l10n, EvaluationsList list, bool narrow) {
    final coming = state.coming;
    final (icon, label, count, detail) = switch (list) {
      EvaluationsList.courses => (
        Icons.menu_book_outlined,
        narrow ? l10n.crsEvByCourseShort : l10n.crsEvByCourse,
        state.courses.length,
        null,
      ),
      EvaluationsList.todo => (
        Icons.edit_outlined,
        l10n.crsEvTodo,
        state.todo.length,
        l10n.crsEvTodoDetail,
      ),
      EvaluationsList.coming => (
        Icons.calendar_today_outlined,
        l10n.crsEvComing,
        coming.length,
        coming.isEmpty
            ? null
            : l10n.crsEvComingDetail(coming.first.eval.daysFrom(state.today)),
      ),
    };
    return CoursHeroChoice(
      selected: state.list == list,
      onTap: () => onList(list),
      semantics: ['$label. $count', ?detail].join('. '),
      builder: (context, ink, muted) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Row(
            spacing: AppSpacing.tight,
            children: [
              Icon(icon, size: AppDimensions.crsMetaIcon, color: ink),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.resultsBannerControl.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: AppSpacing.sm,
            children: [
              Text(
                '$count',
                style: AppTypography.agendaTileFigure.copyWith(color: ink),
              ),
              if (detail != null && !narrow)
                Expanded(
                  child: Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(color: muted),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
