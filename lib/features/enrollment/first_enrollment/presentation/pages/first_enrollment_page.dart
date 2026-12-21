import 'package:flutter/material.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_fab.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_fab_location.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_draft_discarder.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_list_launch.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/documents/first_enrollment_documents.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/pages/first_enrollment_gestures.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/selection/first_enrollment_selection_overlay.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_selection_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_highlight.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_state.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_address.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_rights.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_session.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/pages/first_enrollment_announcer.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/pages/first_enrollment_body.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/pages/first_enrollment_navigation.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/search/first_enrollment_search_fields.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Inscriptions ▸ Première inscription (v2) : la liste de l'année, lue sur la
/// tablette (contrat §1). Liste, critères, tri, vue et page vivent dans
/// l'adresse (Q2) ; F5, Ctrl+R, la page tirée ou la fin d'une synchro
/// relisent en les gardant (I15).
class FirstEnrollmentPage extends StatelessWidget {
  const FirstEnrollmentPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<FirstEnrollmentListCubit>()),
      BlocProvider(create: (_) => FirstEnrollmentSelectionCubit()),
    ],
    child: const _FirstEnrollmentView(),
  );
}

class _FirstEnrollmentView extends StatefulWidget {
  const _FirstEnrollmentView();

  @override
  State<_FirstEnrollmentView> createState() => _FirstEnrollmentViewState();
}

class _FirstEnrollmentViewState extends State<_FirstEnrollmentView> {
  final _controllers = FeSearchControllers();
  final _highlight = FirstEnrollmentHighlight();
  bool _started = false;
  GoRouter? _router;
  bool _inAssistant = false;

  FirstEnrollmentListCubit get _cubit =>
      context.read<FirstEnrollmentListCubit>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final launched = EnrollmentListLaunch.maybe?.takeFirstEnrollment();
    final router = LocationQuery.ownedBy(context);
    if (launched != null) {
      _cubit.apply(FirstEnrollmentSession.apply(launched));
    } else if (router != null) {
      _cubit.apply(
        FirstEnrollmentSession.apply(
          FirstEnrollmentAddress.fromParams({
            for (final key in FirstEnrollmentAddress.keys)
              key: LocationQuery.read(router, key),
          }),
        ),
      );
    }
    _load();
    _router = GoRouter.maybeOf(context)
      ?..routerDelegate.addListener(_onRouteChanged);
  }

  /// L'assistant se pose au-dessus de la liste, qui reste montée : en sortir
  /// (quel que soit le chemin) relit la liste — un brouillon créé ou une
  /// inscription confirmée y apparaît aussitôt.
  void _onRouteChanged() {
    final path = _router?.routerDelegate.currentConfiguration.uri.path;
    final inAssistant = path == AppRoutesNames.premiereInscriptionAssistant;
    if (_inAssistant && !inAssistant && mounted) _cubit.refresh();
    _inAssistant = inAssistant;
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_onRouteChanged);
    _controllers.dispose();
    _highlight.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final year = context
        .read<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .id;
    if (year != null) await _cubit.load(year);
  }

  /// Le dossier ou la reprise d'un brouillon ; au retour, la liste se relit
  /// et la ligne s'éclaire (I7).
  Future<void> _open(FirstEnrollmentRow row) async {
    await FirstEnrollmentNavigation(context).open(row);
    if (!mounted) return;
    await _cubit.refresh();
    if (!mounted) return;
    _highlight.light([row.enrollmentId]);
  }

  Widget _page(
    BuildContext context,
    AppLocalizations l10n, {
    required FirstEnrollmentRights rights,
    required bool online,
    required VoidCallback? create,
  }) {
    final gestures = FirstEnrollmentGestures(
      context,
      rights: rights,
      online: online,
      onOpen: _open,
      highlight: _highlight,
      // Résolu au geste, pas à la construction de la page.
      discardDraft: (id) => getIt<EnrollmentDraftDiscarder>().discard(id),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final size = MediaQuery.sizeOf(context);
        final fab =
            create != null &&
            box.maxWidth < AppBreakpoints.searchUnfoldMin &&
            size.height >= AppBreakpoints.bannerCompactMaxHeight;
        return FirstEnrollmentSelectionOverlay(
          bar: gestures.bar,
          child: AppPageBackground(
            width: PageContentWidth.wide,
            scrollable: true,
            floatingActionButton: fab
                ? EteeloFab(
                    label: l10n.feNewEnrollment,
                    icon: Icons.person_add_alt_1_outlined,
                    onPressed: create,
                  )
                : null,
            floatingActionButtonLocation: const EndFloatEdgeOffsetFabLocation(),
            child: FirstEnrollmentBody(
              rights: rights,
              controllers: _controllers,
              onQuery: _apply,
              onNewEnrollment: create,
              onEnrollThis: create,
              highlight: _highlight,
              today: SchoolTime.today(DateTime.now()),
              callbacks: gestures.row,
              onExport: online ? _export : null,
              exportHint: online ? null : l10n.feNeedsNetwork,
            ),
          ),
        );
      },
    );
  }

  void _export(CashReportFormat format) {
    final state = _cubit.state;
    final view = state.view;
    if (view == null) return;
    FirstEnrollmentDocuments(context).exportList(state.query, view, format);
  }

  /// Changer de liste, de critère, de tri, de vue, de taille de page ou de
  /// « Masquer les désactivés » revient à la page 1 (R8, R16, R17) ; ces
  /// deux derniers sont gardés pour la session.
  void _apply(FirstEnrollmentQuery next) {
    final current = _cubit.state.query;
    final pageOnly = next.copyWith(page: current.page) == current;
    FirstEnrollmentSession.remember(next);
    _cubit.apply(pageOnly ? next : next.copyWith(page: 0));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MultiBlocListener(
      listeners: [
        BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
          listenWhen: (p, c) =>
              p.context?.academicYear.id != c.context?.academicYear.id,
          listener: (_, _) => _load(),
        ),
        // Une relecture : chaque élève coché prend son nouvel état (R10).
        BlocListener<FirstEnrollmentListCubit, FirstEnrollmentListState>(
          listenWhen: (p, c) => p.snapshot != c.snapshot,
          listener: (context, state) => context
              .read<FirstEnrollmentSelectionCubit>()
              .retain(state.snapshot?.rows ?? const []),
        ),
        firstEnrollmentResultsAnnouncer(),
      ],
      child:
          BlocSelector<
            FirstEnrollmentListCubit,
            FirstEnrollmentListState,
            FirstEnrollmentQuery
          >(
            selector: (s) => s.query,
            builder: (context, query) => LocationParamsSync(
              current: FirstEnrollmentAddress.toParams(query),
              onLocation: (values) => _cubit.apply(
                FirstEnrollmentSession.apply(
                  FirstEnrollmentAddress.fromParams(values),
                ),
              ),
              child: PermissionAware(
                builder: (context) {
                  final rights = FirstEnrollmentRights.of(context);
                  final nav = FirstEnrollmentNavigation(context);
                  final create = rights.canEnroll
                      ? () => nav.newEnrollment(_cubit.state.query)
                      : null;
                  return PageActionShortcut(
                    action: PageAction.create,
                    onInvoke: create,
                    child: PageActionShortcut(
                      action: PageAction.find,
                      onInvoke: _controllers.find,
                      child: PageRefreshScope(
                        onRefresh: _cubit.refresh,
                        refreshOnSynced: true,
                        child: OnlineOnly(
                          builder: (context, online) => _page(
                            context,
                            l10n,
                            rights: rights,
                            online: online,
                            create: create,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
    );
  }
}
