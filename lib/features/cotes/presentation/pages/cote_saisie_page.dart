import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/classes/presentation/helpers/classes_list_page_helpers.dart';
import 'package:school_app_flutter/features/classes/presentation/widgets/classes_list_models.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_event.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_save_cubit.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_selection.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_saisie_address.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/list/cote_student_query.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/header/cote_saisie_top.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/states/cote_saisie_states.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_replacement_notice.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_workspace.dart';
import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
import 'package:school_app_flutter/features/resultats/presentation/widgets/states/resultats_results_error_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_eleve_name.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Résultats ▸ Saisie des notes. La classe, la portée, l'élève, la recherche
/// et le filtre de la liste vivent dans l'adresse ([CoteSaisieAddress]) : un
/// F5 les retrouve.
class CoteSaisiePage extends StatefulWidget {
  const CoteSaisiePage({super.key});

  @override
  State<CoteSaisiePage> createState() => _CoteSaisiePageState();
}

class _CoteSaisiePageState extends State<CoteSaisiePage>
    with WidgetsBindingObserver {
  GoRouter? _router;
  bool _openedFromAddress = false;
  String? _addressClassroomId;
  String _classroomName = '';
  CoteSaisieState _previous = const CoteSaisieIdle();

  /// La largeur reçue par la page (barre latérale déduite), relue à chaque
  /// mise en page : c'est elle, et non la fenêtre, qui dit « téléphone ».
  double? _width;

  /// La première classe n'est ouverte d'office qu'une fois : « Changer de
  /// classe » laisse ensuite la page vide.
  bool _defaulted = false;

  /// La classe de l'adresse attend la première mesure pour s'ouvrir.
  bool _openPending = false;

  /// La recherche et le filtre de la liste : au-dessus d'elle, qui va et
  /// vient avec la largeur, et dans l'adresse.
  late CoteStudentQuery _studentQuery;

  /// La vue, le cours et l'étape de la saisie par cours, dans l'adresse.
  late CoteCourseSelection _selection;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _router = LocationQuery.ownedBy(context);
    if (_openedFromAddress) return;
    _openedFromAddress = true;
    final router = _router;
    _studentQuery = CoteSaisieAddress.queryOf(router)
      ..addListener(() => _write(CoteSaisieAddress.ofQuery(_studentQuery)));
    _selection = CoteSaisieAddress.selectionOf(router)
      ..addListener(() => _write(CoteSaisieAddress.ofSelection(_selection)));
    final classroomId = router == null
        ? null
        : LocationQuery.read(router, CoteSaisieAddress.classe);
    if (router == null || classroomId == null) return;
    _addressClassroomId = classroomId;
    _openPending = true;
  }

  /// Appelé à la mise en page : la largeur est enfin connue.
  void _openFromAddress() {
    final router = _router;
    final classroomId = _addressClassroomId;
    if (!_openPending || router == null || classroomId == null) return;
    _openPending = false;
    context.read<CoteSaisieBloc>().add(
      CoteSaisieOpened(
        classroomId,
        scope: CoteSaisieAddress.scopeOf(router),
        eleveId: LocationQuery.read(router, CoteSaisieAddress.eleve),
        singleColumn: _isPhone,
      ),
    );
  }

  bool get _isPhone =>
      (_width ?? MediaQuery.sizeOf(context).width) <
      AppBreakpoints.coteGridPhoneMax;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _studentQuery.dispose();
    _selection.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // `hidden` : l'onglet passe derrière (web), avant même `paused` — sur le
    // web, une fermeture n'arrive jamais jusqu'à `paused`.
    if (state != AppLifecycleState.paused &&
        state != AppLifecycleState.hidden) {
      return;
    }
    unawaited(_commitThenFlush());
  }

  void _flush() => context.read<CoteSaveCubit>().flushNow();

  /// La case en cours s'écrit en perdant le focus, puis la file part. Le
  /// focus ne change qu'au microtask suivant, et l'écriture passe par la
  /// file du bloc : la file n'est envoyée qu'une fois la case écrite, sans
  /// quoi la dernière cote attendrait la synchro suivante. Le bloc et le
  /// cubit sont lus avant d'attendre : la page a pu partir entre-temps.
  Future<void> _commitThenFlush() async {
    final bloc = context.read<CoteSaisieBloc>();
    final save = context.read<CoteSaveCubit>();
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.microtask(() {});
    await bloc.settled();
    if (!save.isClosed) unawaited(save.flushNow());
  }

  /// Une sortie (Précédent, un autre écran) pendant une frappe : la case
  /// s'écrit, puis la file part — aucune question, rien ne se perd.
  Future<bool> _commitBeforeLeaving() async {
    if (mounted) await _commitThenFlush();
    return true;
  }

  /// Sans classe dans l'adresse, la première qui a un barème s'ouvre, comme
  /// sur les autres pages Résultats.
  void _openDefault(
    AcademicYearContext year,
    List<OfflineClassroom> classrooms,
  ) {
    if (_defaulted) return;
    if (_addressClassroomId != null) {
      _defaulted = true;
      return;
    }
    final first = ResultsScopeCatalog.of(year, classrooms).firstClassroom();
    if (first == null) return;
    _defaulted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.read<CoteSaisieBloc>().state is! CoteSaisieIdle) return;
      _open(classrooms.firstWhere((c) => c.id == first.id));
    });
  }

  /// Les classes arrivent encore : rien à annoncer.
  static bool _waiting(ClassroomOfflineState classrooms) =>
      classrooms.classroomsStatus == ClassroomStatus.initial ||
      classrooms.classroomsStatus == ClassroomStatus.loading;

  void _open(OfflineClassroom classroom) {
    final bloc = context.read<CoteSaisieBloc>();
    _classroomName = classroom.name;
    _defaulted = true;
    _flush();
    // Une autre classe, une autre liste : la recherche repart de zéro.
    _studentQuery.reset();
    _selection.resetPlace();
    _write({
      ...CoteSaisieAddress.cleared,
      CoteSaisieAddress.classe: classroom.id,
    });
    bloc.add(CoteSaisieOpened(classroom.id, singleColumn: _isPhone));
  }

  /// Sans entrée d'historique : Précédent quitte l'écran, il ne rejoue pas les
  /// élèves un à un.
  void _write(Map<String, String?> values) {
    final router = _router;
    if (router == null) return;
    Router.neglect(context, () => LocationQuery.write(router, values));
  }

  void _writeAddress(CoteSaisieReady state) => _write({
    CoteSaisieAddress.classe: context.read<CoteSaisieBloc>().classroomId,
    CoteSaisieAddress.portee: state.scope.portee.name,
    CoteSaisieAddress.cible: state.scope.cibleId,
    CoteSaisieAddress.eleve: state.currentId,
  });

  void _clearAddress() {
    _studentQuery.reset();
    _write(CoteSaisieAddress.cleared);
  }

  void _announce(BuildContext context, CoteSaisieReady state) {
    final l10n = AppLocalizations.of(context)!;
    final percent = state.current.pct;
    final name = state.currentEleve.displayName;
    final index = state.currentIndex + 1;
    final total = state.eleves.length;
    final message = percent == null
        ? l10n.coteStudentAnnounceNoGrade(name, index, total)
        : state.current.provisoire
        ? l10n.coteStudentAnnounceProvisional(name, index, total, percent)
        : l10n.coteStudentAnnounce(name, index, total, percent);
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
  }

  void _onStateChanged(
    BuildContext context,
    CoteSaisieState previous,
    CoteSaisieState state,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (state is CoteSaisieIdle) _clearAddress();
    if (state is! CoteSaisieReady) return;
    final bloc = context.read<CoteSaisieBloc>();
    if (previous is! CoteSaisieReady) {
      context.read<CoteSaveCubit>().attach(bloc.classroomId!);
      _writeAddress(state);
      _followStep(state);
      return;
    }
    if (previous.currentId != state.currentId) {
      _writeAddress(state);
      _announce(context, state);
    } else if (previous.scope != state.scope) {
      _flush();
      _writeAddress(state);
    }
    final replacement = state.replacement;
    if (replacement != null && replacement != previous.replacement) {
      showCoteReplacement(
        context,
        state,
        replacement,
        onUndo: () => bloc.add(CoteReplacementUndone(replacement)),
      );
    }
    if (previous.changedNotice != state.changedNotice) {
      AppSnackBar.showInfo(context, l10n.coteChangedNotice(state.changedCount));
    }
    if (previous.storageFailures != state.storageFailures) {
      AppSnackBar.showError(context, l10n.coteStorageFailed);
    }
  }

  String _nameOf(ClassroomOfflineState state, String? classroomId) {
    if (_classroomName.isNotEmpty) return _classroomName;
    return state.classrooms
            .where((c) => c.id == classroomId)
            .firstOrNull
            ?.name ??
        '';
  }

  @override
  Widget build(BuildContext context) {
    // Posé ici, au-dessus de l'attente de l'année : un lien profond ouvre sa
    // classe avant que la page n'ait fini d'arriver, et l'enregistrement doit
    // tout de même s'y attacher.
    final page = BlocListener<CoteSaisieBloc, CoteSaisieState>(
      listenWhen: (previous, current) {
        _previous = previous;
        return true;
      },
      listener: (context, state) => _onStateChanged(context, _previous, state),
      child: BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == AcademicYearContextLoadStatus.success,
        listener: (context, state) => context.read<ClassroomOfflineBloc>().add(
          OfflineClassroomsRequested(
            academicYearId: state.context!.academicYear.id,
          ),
        ),
        child: Builder(builder: _content),
      ),
    );
    // Une frappe en cours, que rien n'a écrite : sur le web, fermer ou
    // recharger l'onglet demande confirmation ; une sortie dans l'appli
    // écrit la case avant de partir. Seule la garde se relit — la page ne
    // se rebâtit pas à chaque frappe.
    final uncommitted = context.read<CoteSaisieBloc>().uncommittedCell;
    final guarded = ValueListenableBuilder<bool>(
      valueListenable: uncommitted,
      child: page,
      builder: (context, _, page) => RouteExitGuard(
        hasUnsavedWork: () => uncommitted.value,
        confirmExit: _commitBeforeLeaving,
        child: page!,
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth;
        _openFromAddress();
        return guarded;
      },
    );
  }

  Widget _content(BuildContext context) {
    final yearContext = context.watch<AcademicYearContextBloc>().state.context;
    if (yearContext == null) {
      return const AppPageBackground(child: CoteSaisieSkeleton());
    }
    final classrooms = context.watch<ClassroomOfflineBloc>().state;
    _openDefault(yearContext, classrooms.classrooms);
    final cycleOptions = ClassesListPageHelpers.buildCycleOptions(
      yearContext.schoolLevelGroups,
      classrooms.classrooms,
    );
    return AppPageBackground(
      width: PageContentWidth.wide,
      scrollable: true,
      child: PageActionShortcut(
        action: PageAction.refresh,
        onInvoke: () => _reload(context),
        child: _body(context, cycleOptions, classrooms),
      ),
    );
  }

  /// L'envoi d'abord : la réponse dira le serveur à jour.
  Future<void> _reload(BuildContext context) async {
    final bloc = context.read<CoteSaisieBloc>();
    await context.read<CoteSaveCubit>().flushNow();
    if (!mounted) return;
    bloc.add(const CoteSaisieRetried());
  }

  Widget _body(
    BuildContext context,
    List<ClassesListCycleOption> cycleOptions,
    ClassroomOfflineState classrooms,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CoteSaisieTop(
          cycleOptions: cycleOptions,
          classroomId:
              context.read<CoteSaisieBloc>().classroomId ?? _addressClassroomId,
          classroomName: _nameOf(
            classrooms,
            context.read<CoteSaisieBloc>().classroomId ?? _addressClassroomId,
          ),
          selection: _selection,
          onClassroom: _open,
          onStep: _pickStep,
        ),
        const SizedBox(height: AppSpacing.lg),
        BlocBuilder<CoteSaisieBloc, CoteSaisieState>(
          buildWhen: (previous, current) =>
              previous.runtimeType != current.runtimeType,
          builder: (context, state) => _zone(context, state, classrooms),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }

  /// L'étape choisie (frise, listes) : la fiche par cours la suit, le
  /// bulletin montre son trimestre.
  void _pickStep(String stepId) {
    final state = context.read<CoteSaisieBloc>().state;
    if (state is! CoteSaisieReady) return;
    _flush();
    _selection.unitId = stepId;
    _followStep(state);
  }

  /// L'adresse et la portée du bulletin suivent l'étape retenue (S4 par
  /// défaut).
  void _followStep(CoteSaisieReady state) {
    final step = state.stepBoard.resolve(_selection.unitId);
    if (step == null) return;
    if (_selection.unitId != step.id) _selection.unitId = step.id;
    final scope = coteScopeForStep(step, singleColumn: _isPhone);
    if (scope != state.scope) {
      context.read<CoteSaisieBloc>().add(CoteScopeChanged(scope));
    }
  }

  Widget _zone(
    BuildContext context,
    CoteSaisieState state,
    ClassroomOfflineState classrooms,
  ) {
    final bloc = context.read<CoteSaisieBloc>();
    return switch (state) {
      CoteSaisieIdle() when !_defaulted && _waiting(classrooms) =>
        const CoteSaisieSkeleton(),
      CoteSaisieIdle() => const CoteSaisieIdleState(),
      CoteSaisieLoading() => const CoteSaisieSkeleton(),
      CoteSaisieEmpty(:final reason) => CoteSaisieEmptyState(
        reason: reason,
        onChangeClass: () => bloc.add(const CoteSaisieClosed()),
      ),
      CoteSaisieFailure(:final type, :final incidentCode) =>
        ResultatsResultsErrorState(
          type: type,
          incidentCode: incidentCode,
          onRetry: () => bloc.add(const CoteSaisieRetried()),
          onReconnect: () =>
              context.read<AuthBloc>().add(const AuthLogoutRequested()),
          onContactAdmin: resultatsContactSupport,
        ),
      CoteSaisieReady(:final classe) => ResultsUnitScope(
        stages: classe.unite.parEtape,
        child: CoteWorkspace(
          classroomName: _nameOf(classrooms, bloc.classroomId),
          onStudentChanged: _flush,
          studentQuery: _studentQuery,
          selection: _selection,
        ),
      ),
    };
  }
}
