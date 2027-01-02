import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/direction_notice.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/helpers/support_contact.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/discard_changes_confirmation.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_step.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/copie/copie_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/copie/copie_event.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/copie/copie_state.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/eval_detail/eval_detail_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/eval_detail/eval_detail_event.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/eval_detail/eval_detail_state.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/publication/publication_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/publication/publication_event.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/publication/publication_state.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/saisie_notes_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/saisie_notes_state.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_cubit.dart';
import 'package:school_app_flutter/features/academics/presentation/export/sujet_copie_pdf.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/evaluation_tools.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/common/eval_sticky_bottom_bar.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/publication/publication_feedback.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/states/eval_saisie_results_error_state.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/sujet/sujet_rejection_banner.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/copy_panel.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/evaluation_actions.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/evaluation_gestures.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/evaluation_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/evaluation_refusals.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/marks_bar.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/marks_saving.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/marks_step.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/publication_panel.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/subject_editor.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/subject_panel.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/subject_writing.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une évaluation ouverte : son bandeau, et ses quatre étapes — le sujet, la
/// copie, les notes, la publication.
class EvaluationPage extends StatelessWidget {
  final CourseEvaluation item;
  final DateTime today;

  /// L'étape demandée ; nulle : celle que l'évaluation appelle.
  final EvaluationStep? step;
  final List<CourseTracking> all;
  final EvaluationTools tools;
  final VoidCallback onBack;

  const EvaluationPage({
    super.key,
    required this.item,
    required this.today,
    required this.step,
    required this.all,
    required this.tools,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final id = item.eval.id;
    return MultiBlocProvider(
      providers: [
        BlocProvider<EvalDetailBloc>(
          create: (_) =>
              GetIt.instance<EvalDetailBloc>()..add(EvalDetailRequested(id)),
        ),
        BlocProvider<CopieBloc>(
          create: (_) =>
              GetIt.instance<CopieBloc>()..add(CopieLogRequested(id)),
        ),
        BlocProvider<PublicationBloc>(
          create: (_) =>
              GetIt.instance<PublicationBloc>()
                ..add(PublicationContextRequested(id)),
        ),
        BlocProvider<SaisieNotesBloc>(
          create: (_) => GetIt.instance<SaisieNotesBloc>(),
        ),
      ],
      child: _EvaluationView(page: this),
    );
  }
}

class _EvaluationView extends StatefulWidget {
  final EvaluationPage page;

  const _EvaluationView({required this.page});

  @override
  State<_EvaluationView> createState() => _EvaluationViewState();
}

class _EvaluationViewState extends State<_EvaluationView>
    with MarksSaving, SubjectWriting {
  /// Résolue une fois : saisir la dernière note ne change pas d'étape sous
  /// les doigts.
  late final EvaluationStep _opened = EvaluationStep.of(
    evaluation,
    widget.page.today,
  );
  void Function()? _unwatch;

  /// Les notes refusées pour un maximum changé, déjà vues.
  Set<String> _toRetype = const {};

  EvaluationPage get _page => widget.page;
  EvaluationStep get _step => _page.step ?? _opened;

  @override
  TrackedEvaluation get evaluation => _page.item.eval;

  EvaluationGestures get _gestures => EvaluationGestures(
    item: _page.item,
    today: _page.today,
    all: _page.all,
    tools: _page.tools,
  );

  @override
  void initState() {
    super.initState();
    loadMarks();
    // Ce qui retenait une publication est peut-être parti.
    _unwatch = _page.tools.watchSends(() {
      if (mounted) unawaited(context.read<EvaluationsCubit>().refresh());
      _readPublication();
    });
  }

  @override
  void didUpdateWidget(_EvaluationView old) {
    super.didUpdateWidget(old);
    final before = old.page.item.eval;
    if (before == evaluation) return;
    context.read<EvalDetailBloc>().add(EvalDetailRequested(evaluation.id));
    _readPublication();
    // Une note refusée à l'envoi : le suivi ne la compte plus, la grille
    // l'apprend.
    final refused =
        !marks.dirty &&
        !marksSaving &&
        before.marks.entered > evaluation.marks.entered;
    if (before.maxPoints != evaluation.maxPoints || refused) loadMarks();
  }

  @override
  void dispose() {
    _unwatch?.call();
    super.dispose();
  }

  /// Un maximum changé par la direction : il se tire tout de suite, sinon la
  /// note se retaperait sur l'ancien.
  void _onGrid(BuildContext context, SaisieNotesState state) {
    onMarksState(context, state);
    if (state.gridStatus != SaisieNotesGridStatus.loaded) return;
    final ids = {
      for (final row in state.rows)
        if (row.note.toRetype) row.studentId,
    };
    final news = ids.difference(_toRetype).isNotEmpty;
    _toRetype = ids;
    if (news) unawaited(context.read<EvaluationsCubit>().load());
  }

  void _readPublication() {
    if (!mounted) return;
    context.read<PublicationBloc>().add(
      PublicationContextRequested(evaluation.id),
    );
  }

  bool get _canReadMarks =>
      PermissionGate.allows(context, const [Perm.academicsGradeRead]);

  @override
  String Function() get newId => _page.tools.newId;

  @override
  void onMarksSaved() => _reread();

  @override
  void onSubjectSaved() => _reread();

  void _reread() {
    unawaited(context.read<EvaluationsCubit>().refresh());
    _readPublication();
  }

  void _show(EvaluationStep step) =>
      context.read<EvaluationsCubit>().showStep(step);

  void _write(EvaluationSujet sujet) {
    _show(EvaluationStep.sujet);
    startSubject(sujet);
  }

  void _reconnect() =>
      context.read<AuthBloc>().add(const AuthLogoutRequested());

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([marks, subject]),
    builder: (context, child) => RouteExitGuard(
      hasUnsavedWork: () => marks.dirty || (subject?.isDirty ?? false),
      isBusy: () => marksSaving,
      confirmExit: () => confirmDiscardChanges(context),
      child: child!,
    ),
    child: PublicationFeedback(
      child: MultiBlocListener(
        listeners: [
          BlocListener<SaisieNotesBloc, SaisieNotesState>(
            listenWhen: (a, b) =>
                a.gridStatus != b.gridStatus || a.rows != b.rows,
            listener: _onGrid,
          ),
          BlocListener<EvalDetailBloc, EvalDetailState>(
            listenWhen: (a, b) => a.sujetSave != b.sujetSave,
            listener: onSubjectState,
          ),
          BlocListener<PublicationBloc, PublicationState>(
            listenWhen: (a, b) =>
                a.outcome != b.outcome &&
                (b.outcome == PublicationOutcome.published ||
                    b.outcome == PublicationOutcome.withdrawn),
            listener: (context, _) =>
                unawaited(context.read<EvaluationsCubit>().refresh()),
          ),
        ],
        child: BlocBuilder<EvalDetailBloc, EvalDetailState>(
          builder: (context, detail) =>
              BlocBuilder<SaisieNotesBloc, SaisieNotesState>(
                builder: (context, grid) => _screen(context, detail, grid),
              ),
        ),
      ),
    ),
  );

  Widget _screen(
    BuildContext context,
    EvalDetailState detail,
    SaisieNotesState grid,
  ) {
    final stopped = _page.item.course.stopped;
    final canWrite =
        !stopped &&
        PermissionGate.allows(context, const [Perm.academicsGradeWrite]);
    final sujet = detail.sujet;
    return AppPageBackground(
      width: PageContentWidth.wide,
      bottomNavigationBar: _bar(detail, grid, canWrite),
      child: PageActionShortcut(
        action: PageAction.refresh,
        onInvoke: () => unawaited(context.read<EvaluationsCubit>().load()),
        child: BlocBuilder<CopieBloc, CopieState>(
          builder: (context, copie) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              EvaluationHero(
                item: _page.item,
                today: _page.today,
                step: _step,
                questions: sujet.questions.length,
                copie: copie,
                sourceClass: _sourceClass,
                onBack: _page.onBack,
                onStep: _show,
                action: detail.status == EvalDetailStatus.ready
                    ? EvaluationActions(
                        gestures: _gestures,
                        step: _step,
                        sujet: sujet,
                        writing: subject != null,
                        canWrite: canWrite,
                        onStep: _show,
                        onWrite: () => _write(sujet),
                      )
                    : null,
              ),
              if (stopped)
                EteeloNotice.warning(
                  AppLocalizations.of(context)!.crsEvStopped,
                ),
              if (evaluation.direction case final touch?
                  when evaluation.publications.notes == null)
                DirectionNotice(touch: touch),
              if (EvaluationRefusals.any(evaluation))
                EvaluationRefusals(
                  eval: evaluation,
                  onRead: canWrite
                      ? (g) => unawaited(_gestures.dismiss(context, g))
                      : null,
                ),
              EtStepSwitcher(
                stepKey: _step,
                forward: true,
                child: switch (detail.status) {
                  EvalDetailStatus.loading => const EteeloListSkeleton(
                    rowCount: 4,
                  ),
                  EvalDetailStatus.failure =>
                    EvalSaisieResultsErrorState.failure(
                      failure: detail.failure!,
                      onRetry: () => context.read<EvalDetailBloc>().add(
                        EvalDetailRequested(evaluation.id),
                      ),
                      onReconnect: _reconnect,
                      onContactAdmin: contactSupport,
                    ),
                  EvalDetailStatus.ready => _stepBody(
                    context,
                    detail,
                    grid,
                    copie,
                    canWrite,
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? get _sourceClass {
    final id = evaluation.sourceEvaluationId;
    if (id == null) return null;
    return _page.all
        .where((c) => c.evaluations.any((e) => e.id == id))
        .firstOrNull
        ?.className;
  }

  Widget _stepBody(
    BuildContext context,
    EvalDetailState detail,
    SaisieNotesState grid,
    CopieState copie,
    bool canWrite,
  ) => switch (_step) {
    EvaluationStep.sujet => _subjectStep(context, detail, canWrite),
    EvaluationStep.copie => CopyPanel(
      content: SujetCopieContent(
        brancheNom: _page.item.course.branche,
        classroomName: _page.item.course.className,
        titre: SuiviLabels.title(context, evaluation),
        dateLabel: SuiviLabels.date(context, evaluation.date),
        maxPoints: evaluation.maxPoints,
        sujet: detail.sujet,
      ),
      state: copie,
      onDiffused: (d) => context.read<CopieBloc>().add(
        CopieDiffused(
          evaluationId: evaluation.id,
          kind: d.kind,
          corrige: d.corrige,
        ),
      ),
    ),
    EvaluationStep.notes => MarksStep(
      eval: evaluation,
      today: _page.today,
      state: grid,
      draft: marks,
      canRead: _canReadMarks,
      canWrite: canWrite && !marksSaving,
      onlineHomework: detail.sujet.cadre.remise?.enLigne ?? false,
      onRetry: loadMarks,
      onReconnect: _reconnect,
    ),
    EvaluationStep.publication => PublicationPanel(
      item: _page.item,
      today: _page.today,
      hasQuestions: detail.sujet.questions.isNotEmpty,
      canPublish: PermissionGate.allowsAccess(
        context,
        kEvaluationPublishAccess,
      ),
      onAnnounce: canWrite && evaluation.rejectionCode == null
          ? () => unawaited(_gestures.announce(context))
          : null,
      onEnterMarks: canWrite ? () => _show(EvaluationStep.notes) : null,
    ),
  };

  Widget _subjectStep(
    BuildContext context,
    EvalDetailState detail,
    bool canWrite,
  ) {
    final sujet = detail.sujet;
    final draft = subject;
    final chapters = _page.item.course.chapterTitlesOf(_page.item.eval);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        if (sujet.envoi == SujetEnvoi.refuse)
          SujetRejectionBanner(
            code: sujet.rejectionCode,
            onResendWithoutMax: () => context.read<EvalDetailBloc>().add(
              EvalDetailSujetResendRequested(evaluation.id),
            ),
          ),
        if (draft != null)
          SubjectEditor(
            draft: draft,
            chapters: chapters,
            maxLocked: detail.progress.maxLocked,
          )
        else
          SubjectPanel(
            sujet: sujet,
            maxPoints: evaluation.maxPoints,
            chapters: chapters,
            onEdit: canWrite ? () => _write(sujet) : null,
            onGive:
                canWrite &&
                    evaluation.rejectionCode == null &&
                    _gestures.targets.isNotEmpty
                ? () => unawaited(_gestures.give(context, sujet))
                : null,
          ),
      ],
    );
  }

  Widget? _bar(EvalDetailState detail, SaisieNotesState grid, bool canWrite) {
    final draft = subject;
    final child = switch (_step) {
      EvaluationStep.sujet when draft != null => SubjectEditorBar(
        draft: draft,
        maxLocked: detail.progress.maxLocked,
        saving: detail.sujetSave == SujetSaveStatus.saving,
        onClose: () => unawaited(closeSubject()),
        onSave: saveSubject,
      ),
      EvaluationStep.notes
          when canWrite &&
              _canReadMarks &&
              grid.gridStatus == SaisieNotesGridStatus.loaded &&
              grid.rows.isNotEmpty &&
              evaluation.canGradeOn(_page.today) =>
        MarksBar(
          draft: marks,
          total: grid.rows.length,
          published: evaluation.publications.notes != null,
          saving: marksSaving,
          onSave: () => unawaited(saveMarks()),
        ),
      _ => null,
    };
    return child == null
        ? null
        : EvalStickyBottomBar(
            width: PageContentWidth.wide,
            child: SessionWriteGate(child: child),
          );
  }
}
