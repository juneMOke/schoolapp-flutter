import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/writes/direction_gestures.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/classroom/classroom_body.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/classroom/classroom_hero.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/course/course_level_body.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/course/course_level_hero.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/sheet/sheet_body.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/sheet/sheet_hero.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programmes_states.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le niveau ouvert : son bandeau, puis son contenu ou son état.
class ClassEvaluationsView extends StatelessWidget {
  final ClassEvaluationsState state;
  final ClassEvaluationsCubit cubit;
  final DateTime today;

  /// Les gestes s'écrivent en ligne.
  final bool online;

  const ClassEvaluationsView({
    super.key,
    required this.state,
    required this.cubit,
    required this.today,
    this.online = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gestures = DirectionGestures.of(context, cubit, online: online);
    final (hero, body) = state.evaluationId != null
        ? (
            SheetHero(
              state: state,
              cubit: cubit,
              today: today,
              gestures: gestures,
            ),
            _level(
              state.sheetLevel,
              (data) => SheetBody(
                data: data,
                tab: state.shownSheetTab,
                course: state.courseOf(data),
                today: today,
                onOpen: (id) =>
                    cubit.openEvaluation(id, courseId: data.courseId),
              ),
            ),
          )
        : state.courseId != null
        ? (
            CourseLevelHero(state: state, cubit: cubit, gestures: gestures),
            _level(
              state.courseLevel,
              (data) => CourseLevelBody(
                data: data,
                tab: state.courseTab,
                followedId: state.followedId,
                cubit: cubit,
                today: today,
              ),
            ),
          )
        : (
            ClassroomHero(state: state, cubit: cubit, today: today),
            state.classes?.isEmpty ?? false
                ? EteeloEmptyResult(
                    label: l10n.occNoClassTitle,
                    description: l10n.occNoClassHint,
                    medallionIcon: Icons.assignment_outlined,
                    fullWidthCard: true,
                  )
                : _level(
                    state.classroomLevel,
                    (data) => ClassroomBody(
                      data: data,
                      view: state.view,
                      cubit: cubit,
                      today: today,
                    ),
                  ),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        hero,
        EtStepSwitcher(
          stepKey: (
            state.classroomId,
            state.courseId,
            state.evaluationId,
            state.view,
            state.courseTab,
            state.evaluationId == null ? null : state.shownSheetTab,
          ),
          forward: true,
          child: body,
        ),
      ],
    );
  }

  Widget _level<T>(Level<T> level, Widget Function(T data) ready) =>
      switch (level) {
        Level(:final data?) => ready(data),
        Level(load: LevelLoad.failure, :final failure) =>
          ProgrammesResultsErrorState(
            failure: failure,
            onRetry: () => unawaited(cubit.load()),
          ),
        _ => const ProgrammesSkeleton(),
      };
}
