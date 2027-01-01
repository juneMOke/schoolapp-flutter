import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_figures.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programmes_states.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/teacher_courses_cubit.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/helpers/teacher_course_labels.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/class_lines.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La première page : tous les cours de l'enseignant.
class CoursesList extends StatelessWidget {
  final TeacherCoursesState state;
  final ValueChanged<TeacherCoursesView> onView;
  final ValueChanged<TeacherCourse> onOpen;
  final void Function(List<TeacherCourse> courses, int index) onPreview;
  final VoidCallback onRetry;

  const CoursesList({
    super.key,
    required this.state,
    required this.onView,
    required this.onOpen,
    required this.onPreview,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final courses = state.data.courses;
    final ready = state.load == TeacherCoursesLoad.ready && courses.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        CoursHero(
          eyebrow: l10n.mcrEyebrow,
          title: l10n.mcrTitle,
          meta: [
            if (ready) ...[
              CoursHeroMeta(
                Icons.menu_book_outlined,
                l10n.mcrCourses(courses.length),
              ),
              CoursHeroMeta(
                Icons.people_outline_rounded,
                l10n.opgClasses(
                  {
                    for (final c in courses)
                      for (final room in c.programme.classes) room.id,
                  }.length,
                ),
              ),
            ],
          ],
          blocks: [
            if (ready)
              CoursHeroFigures<TeacherCoursesView>(
                semanticsLabel: l10n.mcrViews,
                selected: state.view,
                onSelected: onView,
                figures: [
                  (
                    value: TeacherCoursesView.all,
                    icon: Icons.menu_book_outlined,
                    label: AgendaHero.isNarrow(context)
                        ? l10n.mcrAllShort
                        : l10n.mcrAll,
                    count: courses.length,
                    detail: null,
                  ),
                  (
                    value: TeacherCoursesView.late,
                    icon: Icons.history_rounded,
                    label: l10n.opgLate,
                    count: state.data.lateOnes.length,
                    detail: l10n.opgLateDetail,
                  ),
                ],
              ),
          ],
        ),
        switch (state.load) {
          TeacherCoursesLoad.loading => const ProgrammesSkeleton(),
          TeacherCoursesLoad.failure => ProgrammesResultsErrorState(
            failure: state.failure,
            onRetry: onRetry,
          ),
          TeacherCoursesLoad.ready =>
            courses.isEmpty ? _empty(l10n) : _panel(l10n),
        },
      ],
    );
  }

  Widget _empty(AppLocalizations l10n) {
    final waiting = state.data.awaitingFirstPull;
    return EteeloEmptyResult(
      label: waiting ? l10n.mcrWaitingTitle : l10n.mcrEmptyTitle,
      description: waiting ? l10n.mcrWaitingHint : l10n.mcrEmptyHint,
      medallionIcon: waiting
          ? Icons.cloud_download_outlined
          : Icons.menu_book_outlined,
      fullWidthCard: true,
      primaryAction: waiting
          ? KubaButton(
              label: l10n.mcrWaitingAction,
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            )
          : null,
    );
  }

  Widget _panel(AppLocalizations l10n) {
    final shown = state.shown;
    return EtStepSwitcher(
      stepKey: state.view,
      forward: state.view == TeacherCoursesView.late,
      child: ResultsPanel(
        icon: Icons.menu_book_outlined,
        tone: AppColors.bleuArdoise,
        toneSoft: AppColors.bleuArdoiseSoft,
        title: state.view == TeacherCoursesView.all
            ? l10n.mcrListTitle
            : l10n.mcrLateTitle,
        subtitle: l10n.mcrListHint,
        child: shown.isEmpty
            ? ProgrammeEmptyLine(l10n.mcrNoLate)
            : _table(l10n, shown),
      ),
    );
  }

  Widget _table(AppLocalizations l10n, List<TeacherCourse> shown) => Builder(
    builder: (context) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final widths = <double?>[
        AppDimensions.mcrColCourse * scale,
        null,
        AppDimensions.mcrColLessons * scale,
        AppDimensions.opgColActions * scale,
      ];
      return SuiviTable(
        minWidth:
            AppDimensions.mcrColClassesMin * scale +
            widths.nonNulls.reduce((a, b) => a + b),
        widths: widths,
        headers: [
          l10n.mcrColCourse,
          l10n.mcrColClasses,
          l10n.mcrColLessons,
          l10n.opgColActions,
        ],
        count: shown.length,
        onOpen: (i) => onPreview(shown, i),
        cells: (context, i) => [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
            child: _lead(l10n, shown[i]),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.xl),
            child: TeacherClassLines(shown[i]),
          ),
          _lessons(l10n, shown[i], detailed: true),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: AppSpacing.sm,
            children: [
              Flexible(child: _open(l10n, shown[i])),
              _eye(l10n, shown, i),
            ],
          ),
        ],
        card: (context, i) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            _lead(l10n, shown[i], lessons: true),
            TeacherClassLines(shown[i]),
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(child: _open(l10n, shown[i])),
                _eye(l10n, shown, i),
              ],
            ),
          ],
        ),
      );
    },
  );

  Widget _lead(
    AppLocalizations l10n,
    TeacherCourse course, {
    bool lessons = false,
  }) => SuiviLead(
    tile: ProgrammeTile(
      color: AppColors.bleuArdoise,
      size: AppDimensions.crsTileHero * 0.8,
      text: TeacherCourseLabels.level(course),
    ),
    title: course.programme.summary.subject,
    subtitle: TeacherCourseLabels.classes(l10n, course),
    pills: lessons ? _lessons(l10n, course) : null,
  );

  /// « 5 leçons prêtes sur 67 », ou ce que compte le programme.
  Widget _lessons(
    AppLocalizations l10n,
    TeacherCourse course, {
    bool detailed = false,
  }) {
    final total = course.programme.summary.lessons;
    final ready = course.readyCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          ready > 0
              ? l10n.mcrReadyOf(ready, total)
              : l10n.mcrInProgramme(total),
          style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w600),
        ),
        if (detailed && ready == 0 && total > 0)
          Text(
            l10n.mcrNoneWritten,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
      ],
    );
  }

  Widget _open(AppLocalizations l10n, TeacherCourse course) => KubaButton(
    label: l10n.opgOpen,
    icon: Icons.menu_book_outlined,
    tone: KubaButtonTone.secondary,
    squared: true,
    dense: true,
    onPressed: () => onOpen(course),
  );

  Widget _eye(AppLocalizations l10n, List<TeacherCourse> shown, int i) =>
      EteeloRowEyeButton(
        tooltip: l10n.opgPreview(
          '${shown[i].programme.summary.subject}, '
          '${shown[i].programme.levelName}',
        ),
        onPressed: () => onPreview(shown, i),
      );
}
