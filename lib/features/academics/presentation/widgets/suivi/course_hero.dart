import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_switch.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_choice.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'un cours ouvert : ses semestres et leurs périodes en cartes.
class CourseHero extends StatelessWidget {
  final CourseTracking course;
  final CoursePeriod? period;
  final DateTime today;
  final VoidCallback onBack;
  final ValueChanged<CoursePeriod> onPeriod;

  /// Nul : le compte ne peut pas créer.
  final VoidCallback? onCreate;

  const CourseHero({
    super.key,
    required this.course,
    required this.period,
    required this.today,
    required this.onBack,
    required this.onPeriod,
    required this.onCreate,
  });

  CourseSemester? get _semester {
    final shown = period;
    return shown == null
        ? course.semesters.firstOrNull
        : course.semesterOf(shown.id, exam: shown.isExam);
  }

  /// Changer de semestre ouvre sa période en cours, sinon sa première.
  void _openSemester(CourseSemester semester) {
    final current = course.currentOn(today);
    final target =
        semester.periods.where((p) => p == current).firstOrNull ??
        semester.periods.firstOrNull;
    if (target != null) onPeriod(target);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = AgendaHero.isNarrow(context);
    final semester = _semester;
    final todo = course.todoOn(today);
    return CoursHero(
      back: (l10n.crsEvBack, onBack),
      leading: CoursClassTile(
        className: course.className,
        toneIndex: course.toneIndex,
        size: AppDimensions.crsTileHero,
      ),
      eyebrow: SuiviLabels.classRoom(l10n, course),
      title: l10n.crsEvCourseTitle(
        SuiviLabels.elides(course.branche),
        course.branche.toLowerCase(),
      ),
      meta: [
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
      action: onCreate == null
          ? null
          : KubaButton(
              label: l10n.crsEvNew,
              icon: Icons.add_rounded,
              onPressed: onCreate,
            ),
      blocks: [
        if (semester != null && course.semesters.length > 1)
          Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: narrow ? null : 1,
            child: ResultsBannerSwitch<String>(
              semanticsLabel: l10n.crsEvSemestersSemantics,
              expand: narrow,
              selected: semester.id,
              onSelected: (id) =>
                  _openSemester(course.semesters.firstWhere((s) => s.id == id)),
              options: [
                for (final s in course.semesters)
                  (
                    value: s.id,
                    icon: Icons.date_range_rounded,
                    label: SuiviLabels.semester(l10n, course, s.ordre),
                  ),
              ],
            ),
          ),
        if (semester != null)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                for (final p in semester.periods)
                  Expanded(child: _card(l10n, p, narrow)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _card(AppLocalizations l10n, CoursePeriod p, bool narrow) {
    final count = p.evaluations.length;
    final name = narrow && !p.isExam
        ? p.intitule?.libelleCourt ?? l10n.crsEvPeriodShort(p.ordre)
        : SuiviLabels.period(l10n, p);
    final current = p == course.currentOn(today);
    final counted = narrow
        ? l10n.crsEvEvaluationsShort(count)
        : l10n.crsEvEvaluations(count);
    final detail = current && !narrow ? l10n.crsEvCurrent(counted) : counted;
    final todo = p.todoOn(today);
    return CoursHeroChoice(
      selected: p.id == period?.id && p.isExam == period?.isExam,
      dashed: count == 0,
      onTap: () => onPeriod(p),
      semantics: [
        SuiviLabels.period(l10n, p),
        detail,
        if (p.closed) l10n.crsEvClosed,
        if (todo > 0) l10n.crsEvTodoCount(todo),
      ].join('. '),
      builder: (context, ink, muted) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs / 2,
              children: [
                Text(
                  name,
                  style: AppTypography.resultsBannerControl.copyWith(
                    color: ink,
                  ),
                ),
                Text(
                  detail,
                  style: AppTypography.bodySmall.copyWith(color: muted),
                ),
              ],
            ),
          ),
          if (todo > 0)
            _Count(todo)
          else if (p.closed)
            Icon(
              Icons.check_rounded,
              size: AppDimensions.agendaActionIcon,
              color: ink,
            ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  final int count;

  const _Count(this.count);

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(
      minWidth: AppDimensions.crsCountBadge,
      minHeight: AppDimensions.crsCountBadge,
    ),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    decoration: const BoxDecoration(
      color: AppColors.terreCuite,
      borderRadius: AppRadius.brPill,
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Text(
        '$count',
        style: AppTypography.labelSmall.copyWith(
          color: AppColors.textOnDark,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
