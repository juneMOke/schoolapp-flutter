import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_navigation.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/presentation/cubit/class_courses_cubit.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/class_courses_hero.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/class_courses_list.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/stopped_courses.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programmes_states.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de la classe, puis les cours que montre la tuile choisie.
class ClassCoursesView extends StatelessWidget {
  final ClassCoursesState state;
  final ClassCoursesCubit cubit;
  final ValueChanged<ClassCourse> onEdit;

  const ClassCoursesView({
    super.key,
    required this.state,
    required this.cubit,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      ClassCoursesHero(state: state, cubit: cubit),
      switch (state.load) {
        CoursesLoad.loading => const ProgrammesSkeleton(),
        CoursesLoad.failure => ProgrammesResultsErrorState(
          failure: state.failure,
          onRetry: () => unawaited(cubit.load()),
        ),
        CoursesLoad.ready => _ready(context),
      },
    ],
  );

  Widget _ready(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = state.data;
    if (data == null) {
      return _empty(l10n.occNoClassTitle, l10n.occNoClassHint);
    }
    if (data.all.isEmpty) {
      return _empty(
        l10n.occEmptyTitle(data.name),
        data.withoutGrid ? l10n.occNoGridHint : l10n.occEmptyHint,
      );
    }
    final (icon, title, hint, none) = switch (state.view) {
      CoursesView.all => (
        Icons.menu_book_outlined,
        l10n.occListTitle(data.name),
        l10n.occListHint,
        l10n.occAllStopped,
      ),
      CoursesView.toPlace => (
        Icons.calendar_today_outlined,
        l10n.occToPlace,
        l10n.occToPlaceHint,
        l10n.occNoneToPlace,
      ),
      CoursesView.toAssign => (
        Icons.person_outline_rounded,
        l10n.occToAssignTitle,
        l10n.occToAssignHint,
        l10n.occNoneToAssign,
      ),
    };
    final shown = state.shown;
    final stopped = state.stopped;
    final list = ResultsPanel(
      icon: icon,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: title,
      subtitle: shown.isEmpty ? null : hint,
      action: state.view == CoursesView.toPlace && shown.isNotEmpty
          ? KubaButton(
              label: l10n.occTimetable,
              icon: Icons.calendar_today_outlined,
              tone: KubaButtonTone.secondary,
              squared: true,
              onPressed: () =>
                  CoursNavigation.openClassTimetable(context, data.classroomId),
            )
          : null,
      child: shown.isEmpty
          ? ProgrammeEmptyLine(none)
          : ClassCoursesList(
              domains: shown,
              all: data.domains,
              savedId: state.savedId,
              onOpen: (c) => cubit.openCourse(c.id),
              onEdit: onEdit,
            ),
    );
    return EtStepSwitcher(
      stepKey: (state.classroomId, state.view),
      forward: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          list,
          if (stopped.isNotEmpty)
            StoppedCourses(
              courses: stopped,
              savedId: state.savedId,
              onOpen: (c) => cubit.openCourse(c.id),
            ),
        ],
      ),
    );
  }

  static Widget _empty(String title, String hint) => EteeloEmptyResult(
    label: title,
    description: hint,
    medallionIcon: Icons.menu_book_outlined,
    fullWidthCard: true,
  );
}
