import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/support_contact.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/navigation/screen_back_scope.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_step.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_navigation.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/evaluation_tools.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/evaluation_creation_popin.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/course_state.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_cubit.dart';
import 'package:school_app_flutter/features/academics/presentation/pages/evaluation_page.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/states/my_courses_results_error_state.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluations_board.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluations_hero.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Cours ▸ Mes évaluations : trois listes, un cours par période, une
/// évaluation. L'adresse retient la liste, le cours, la période et
/// l'évaluation.
class EvaluationsPage extends StatefulWidget {
  final EvaluationTools tools;

  const EvaluationsPage({super.key, required this.tools});

  static const listParam = 'liste';
  static const courseParam = CoursNavigation.courseParam;
  static const periodParam = 'periode';
  static const examParam = 'examen';
  static const evaluationParam = CoursNavigation.evaluationParam;
  static const stepParam = 'etape';

  @override
  State<EvaluationsPage> createState() => _EvaluationsPageState();
}

class _EvaluationsPageState extends State<EvaluationsPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<EvaluationsCubit>().load());
  }

  static void _follow(EvaluationsCubit cubit, Map<String, String?> values) {
    final exam = values[EvaluationsPage.examParam];
    cubit.follow(
      list:
          EvaluationsList.values
              .where((l) => l.name == values[EvaluationsPage.listParam])
              .firstOrNull ??
          EvaluationsList.courses,
      courseId: values[EvaluationsPage.courseParam],
      periodId: exam ?? values[EvaluationsPage.periodParam],
      exam: exam != null,
      evaluationId: values[EvaluationsPage.evaluationParam],
      step: EvaluationStep.values
          .where((s) => s.name == values[EvaluationsPage.stepParam])
          .firstOrNull,
    );
  }

  /// L'adresse a changé (Précédent, un lien). Celle qui referme l'évaluation
  /// ouverte pose d'abord la question d'une saisie en cours ; refusée,
  /// l'adresse revient.
  Future<void> _onLocation(
    EvaluationsCubit cubit,
    Map<String, String?> values,
  ) async {
    final open = cubit.state.evaluationId;
    if (open != null && values[EvaluationsPage.evaluationParam] != open) {
      final leave = RouteExitGuard.mayLeave(context);
      final left = leave is bool ? leave : await leave;
      if (!mounted) return;
      if (!left) {
        final router = LocationQuery.ownedBy(context);
        if (router != null) LocationQuery.write(router, _params(cubit.state));
        return;
      }
    }
    _follow(cubit, values);
  }

  static Map<String, String?> _params(EvaluationsState state) => {
    EvaluationsPage.listParam: state.list == EvaluationsList.courses
        ? null
        : state.list.name,
    EvaluationsPage.courseParam: state.courseId,
    EvaluationsPage.periodParam: state.periodIsExam ? null : state.periodId,
    EvaluationsPage.examParam: state.periodIsExam ? state.periodId : null,
    EvaluationsPage.evaluationParam: state.evaluationId,
    EvaluationsPage.stepParam: state.step?.name,
  };

  /// Un cran en arrière : l'évaluation, puis le cours. Une saisie en cours
  /// pose d'abord sa question.
  Future<void> _back(EvaluationsCubit cubit) async {
    if (!await RouteExitGuard.mayLeave(context) || !mounted) return;
    cubit.state.evaluationId != null
        ? cubit.closeEvaluation()
        : cubit.closeCourse();
  }

  Future<void> _create(CourseTracking course) async {
    final cubit = context.read<EvaluationsCubit>();
    final state = cubit.state;
    final created = await showKubaPopin<CreatedEvaluations>(
      context,
      EvaluationCreationPopin(
        course: course,
        all: state.courses,
        period: state.course == course ? state.period : null,
        today: state.today,
        create: widget.tools.create,
        days: (c) => widget.tools.days(c, state.today),
        newId: widget.tools.newId,
      ),
    );
    if (created == null) return;
    await cubit.refresh();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final classes = [
      for (final c in created.courses)
        ClassroomIdentity.fromName(c.className).tag,
    ];
    final names = classes.length == 1
        ? classes.single
        : l10n.crsNwAnd(
            classes.take(classes.length - 1).join(', '),
            classes.last,
          );
    AppSnackBar.showSuccess(
      context,
      created.draft
          ? l10n.crsNwDrafted(classes.length, names)
          : l10n.crsNwAnnounced(classes.length, names),
    );
    // Une classe : son évaluation. Plusieurs : le cours d'où l'on vient.
    if (created.ids.length == 1) cubit.openEvaluation(created.ids.single);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<EvaluationsCubit, EvaluationsState>(builder: _screen);

  Widget _screen(BuildContext context, EvaluationsState state) {
    final cubit = context.read<EvaluationsCubit>();
    final open = state.evaluation;
    return LocationParamsSync(
      current: _params(state),
      onLocation: (values) => unawaited(_onLocation(cubit, values)),
      child: ScreenBackScope(
        canPop: state.courseId == null && state.evaluationId == null,
        onBack: () => _back(cubit),
        child: open != null
            ? EvaluationPage(
                key: ValueKey(open.eval.id),
                item: open,
                today: state.today,
                step: state.step,
                all: state.courses,
                tools: widget.tools,
                onBack: () => unawaited(_back(cubit)),
              )
            : AppPageBackground(
                width: PageContentWidth.wide,
                child: PageActionShortcut(
                  action: PageAction.refresh,
                  onInvoke: () => unawaited(cubit.load()),
                  child: OnlineOnly(
                    builder: (context, online) => _body(state, cubit, online),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _body(EvaluationsState state, EvaluationsCubit cubit, bool online) {
    final canCreate = PermissionGate.allows(context, const [
      Perm.academicsGradeWrite,
    ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        if (!online && state.status == EvaluationsStatus.ready)
          EteeloNotice.warning(AppLocalizations.of(context)!.crsEvOffline),
        switch (state.status) {
          EvaluationsStatus.loading => _Loading(state: state),
          EvaluationsStatus.failure => MyCoursesResultsErrorState(
            type: CourseErrorType.of(state.failure ?? const StorageFailure()),
            onRetry: () => unawaited(cubit.load()),
            onReconnect: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
            onContactAdmin: contactSupport,
          ),
          EvaluationsStatus.ready => EvaluationsBoard(
            state: state,
            cubit: cubit,
            readSujet: widget.tools.readSujet,
            onCreate: canCreate ? (c) => unawaited(_create(c)) : null,
          ),
        },
      ],
    );
  }
}

/// Le bandeau déjà là, le tableau en fantôme.
class _Loading extends StatelessWidget {
  final EvaluationsState state;

  const _Loading({required this.state});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      EvaluationsHero(state: state, onList: (_) {}),
      for (var i = 0; i < 4; i++)
        const EteeloSkeletonBox(
          height: AppDimensions.crsTileHero + AppSpacing.xl,
          borderRadius: AppRadius.brLg,
        ),
    ],
  );
}
