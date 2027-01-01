import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/presentation/cubit/class_courses_cubit.dart';
import 'package:school_app_flutter/features/class_courses/presentation/helpers/class_course_labels.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/course_teacher_avatar.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la fenêtre demande en se refermant ; [stop] arrête ou reprend.
enum CourseAction { edit, stop }

typedef CourseGesture = ({ClassCourse course, CourseAction action});

/// Un cours en entier. Il suit `state.courseId` ; ‹ › passent au voisin dans
/// la liste affichée. Refermée par un bouton, elle rend
/// le geste demandé.
class CoursePreviewPopin extends StatelessWidget {
  final ClassCoursesCubit cubit;

  const CoursePreviewPopin({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ClassCoursesCubit, ClassCoursesState>(
        bloc: cubit,
        // Pendant la sortie, le cours reste à l'écran.
        buildWhen: (_, next) => next.data?.course(next.courseId) != null,
        builder: (context, state) {
          final course = state.data?.course(state.courseId);
          return course == null
              ? const SizedBox.shrink()
              : _popin(context, state, course);
        },
      );

  Widget _popin(
    BuildContext context,
    ClassCoursesState state,
    ClassCourse course,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final shown = course.stopped
        ? state.stopped
        : [for (final d in state.shown) ...d.courses];
    final index = shown.indexWhere((c) => c.id == course.id);
    final domain = state.data!.domains
        .where((d) => d.courses.contains(course))
        .firstOrNull
        ?.label;
    void ask(CourseAction action) =>
        Navigator.of(context).pop((course: course, action: action));
    void edit() => ask(CourseAction.edit);
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: ProgrammeTile(
        color: course.stopped ? AppColors.textMutedAa : AppColors.bleuArdoise,
        size: AppDimensions.crsTileHero,
      ),
      overtitle: state.data!.name,
      title: course.branch,
      head: [
        if ([?domain, ?course.subject].join(' · ') case final text
            when text.isNotEmpty)
          Text(
            text,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.kubaBannerOn,
            ),
          ),
        if (ClassCourseLabels.stopped(context, course) case final text?)
          CoursHeroMeta(Icons.block_rounded, text),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _teacher(l10n, course, edit),
                // Arrêté, il n'a plus d'heures à placer.
                if (!course.stopped) ...[
                  const Divider(height: AppSpacing.xl, color: AppColors.border),
                  _week(context, l10n, course),
                ],
              ],
            ),
          ),
          _scale(l10n, course),
          KubaPopinCard(
            child: PopinCardTitle(
              icon: Icons.layers_outlined,
              title: l10n.occProgramme,
              detail: ClassCourseLabels.programme(l10n, course),
            ),
          ),
          KubaPopinCard(
            child: PopinCardTitle(
              icon: Icons.assignment_outlined,
              title: l10n.occEvaluations,
              detail: l10n.occEvaluationCount(course.evaluations),
            ),
          ),
        ],
      ),
      foot: PopinPager(
        index: index < 0 ? 0 : index,
        count: index < 0 ? 1 : shown.length,
        onIndex: (i) => cubit.openCourse(shown[i].id),
        previousTooltip: l10n.occPrevious,
        nextTooltip: l10n.occNext,
        label: course.stopped ? l10n.occResume : l10n.occEdit,
        icon: course.stopped ? Icons.replay_rounded : Icons.edit_outlined,
        onOpen: () =>
            ask(course.stopped ? CourseAction.stop : CourseAction.edit),
        secondary: course.stopped
            ? null
            : KubaButton(
                label: l10n.occStop,
                icon: Icons.block_rounded,
                tone: KubaButtonTone.outline,
                onPressed: () => ask(CourseAction.stop),
              ),
      ),
    );
  }

  Widget _teacher(
    AppLocalizations l10n,
    ClassCourse course,
    VoidCallback onAssign,
  ) => switch (course.teacher) {
    final teacher? => SuiviLead(
      tile: CourseTeacherAvatar(teacher, size: AppDimensions.crsTile),
      title: ClassCourseLabels.teacher(l10n, teacher),
      subtitle: l10n.occTeacherLoad(teacher.load),
    ),
    null => Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l10n.occNoTeacher, style: AppTypography.bodyMedium),
        if (!course.stopped)
          KubaButton(
            label: l10n.occAssign,
            tone: KubaButtonTone.secondary,
            dense: true,
            onPressed: onAssign,
          ),
      ],
    ),
  };

  Widget _week(
    BuildContext context,
    AppLocalizations l10n,
    ClassCourse course,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            course.hours == null
                ? l10n.occHoursUnset
                : l10n.occHours(course.hours!),
            style: AppTypography.titleSmall,
          ),
          if (ClassCourseLabels.placement(l10n, course) case final text?)
            Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: course.toPlace
                    ? AppColors.warningInk
                    : AppColors.textMutedAa,
              ),
            ),
        ],
      ),
      if (course.sessions.isNotEmpty)
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final s in course.sessions)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.bleuArdoiseSoft,
                  borderRadius: AppRadius.brSm,
                ),
                child: Text(
                  ClassCourseLabels.session(context, s),
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.bleuArdoise,
                  ),
                ),
              ),
          ],
        ),
    ],
  );

  Widget _scale(AppLocalizations l10n, ClassCourse course) {
    Widget figure(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        ),
        Text(value, style: AppTypography.titleSmall),
      ],
    );
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          PopinCardTitle(
            icon: Icons.grid_view_outlined,
            title: l10n.occColScale,
          ),
          Wrap(
            spacing: AppSpacing.xxl,
            runSpacing: AppSpacing.sm,
            children: [
              figure(l10n.occPeriod, l10n.occScale(course.periodMax)),
              figure(
                l10n.occExamLabel,
                course.examMax == 0
                    ? l10n.occNoExam
                    : l10n.occScale(course.examMax),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
