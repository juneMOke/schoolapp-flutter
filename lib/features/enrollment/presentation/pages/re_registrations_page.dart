import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_list_launch.dart';
import 'dart:async';

import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/re_registration/class_reenrollment_banner.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/re_registration/re_registration_arrears_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_previous_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_local_list_bloc.dart';
import 'package:school_app_flutter/features/enrollment/presentation/contracts/enrollment_listing_view_mode.dart';
import 'package:school_app_flutter/features/enrollment/presentation/constants/enrollment_page_layout.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_intent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_origin.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_search_command_handlers.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/re_registrations_page_helpers.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/bootstrap_context_error.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_listing_page_contracts.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_listing_page_scaffold.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/re_registration_search_form.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/re_registration/re_registration_empty_before_search.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/results/enrollment_results_bar.dart';
import 'package:school_app_flutter/features/student_photo/presentation/widgets/photo_session_button.dart';

class ReRegistrationsPage extends StatefulWidget {
  const ReRegistrationsPage({super.key});

  @override
  State<ReRegistrationsPage> createState() => _ReRegistrationsPageState();
}

class _ReRegistrationsPageState extends State<ReRegistrationsPage> {
  EnrollmentListingViewMode _preferredViewMode = EnrollmentListingViewMode.auto;
  static const String _adminEmail = 'support@school.local';

  @override
  void initState() {
    super.initState();
    // Les filtres de la Première inscription ne suivent pas ici, et
    // « Arriérés » repart de « Tous » à chaque visite.
    context.read<EnrollmentLocalListBloc>()
      ..add(const LocalListDossierFilterChanged(DossierFilter.all))
      ..add(const LocalListClassroomFilterChanged(null))
      ..add(const LocalListArrearsFilterChanged(ArrearsFilter.all));
    // Arrivée depuis l'encart « Élèves avec arriérés » (R30) : la liste
    // s'ouvre déjà filtrée, toute la cohorte.
    final launched = EnrollmentListLaunch.maybe?.takeArrears();
    if (launched != null) {
      context.read<EnrollmentLocalListBloc>()
        ..add(LocalListArrearsFilterChanged(launched))
        ..add(
          const LocalListByAcademicInfoRequested(
            firstName: '',
            lastName: '',
            surname: '',
            schoolLevelGroupId: '',
            schoolLevelId: '',
          ),
        );
    }
    // Absent d'un harnais de test qui ne monte pas la file : rien à écouter.
    final batches = getIt.isRegistered<ReenrollmentBatchRepository>()
        ? getIt<ReenrollmentBatchRepository>()
        : null;
    _batchChanges = batches?.changes.listen((_) {
      if (!mounted) return;
      context.read<EnrollmentLocalListBloc>().add(
        const LocalListRefreshRequested(),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AcademicYearPreviousContextBloc>().add(
        const AcademicYearPreviousContextRequested(),
      );
    });
  }

  /// Un lot tranché par le serveur (ou mis en file) : la liste se relit.
  StreamSubscription<void>? _batchChanges;

  @override
  void dispose() {
    _batchChanges?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppPageBackground(
      width: PageContentWidth.wide,
      scrollable: true,
      child: EnrollmentListingPageScaffold(
        readyKey: 're-reg-content',
        bootstrapBuilder: _buildPreviousYearBootstrap,
        searchSectionBuilder: _buildAcademicSearchSection,
        onSearchCommand:
            EnrollmentSearchCommandHandlers.dispatchThroughLocalListBloc,
        // Read-your-writes : au retour du détail, on rafraîchit le vivier — le
        // candidat qu'on vient de commencer à réinscrire réapparaît alors comme
        // son dossier (repris au tap), plus comme candidat frais.
        onDetailReturned: () => context.read<EnrollmentLocalListBloc>().add(
          const LocalListRefreshRequested(),
        ),
        resultsSummaryBuilder: (context, state, screenCtx) {
          if (state.summariesQueryType !=
              EnrollmentSummaryQueryType.byAcademicInfo) {
            return const SizedBox.shrink();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              EnrollmentResultsBar(
                count: state.summariesTotalElements,
                isLoading:
                    state.summariesStatus == EnrollmentLoadStatus.loading,
                onRefresh: screenCtx.onRefreshRequested,
                showStatusBadge: false,
                onViewModeChanged: _onViewModeChanged,
                currentViewMode: _preferredViewMode,
                extraActions: const [PhotoSessionButton()],
              ),
              // R23 : la classe entière se réinscrit d'un geste.
              const ClassReenrollmentBanner(),
            ],
          );
        },
        // Routage du tap (option b : éditable ⟺ brouillon DRAFT) :
        //  - candidat brut (`enrollmentId` vide) → seed d'un brouillon RE depuis
        //    la cohorte N-1 (origine reRegistration) ;
        //  - dossier FINALISÉ → consultation local-first (origine
        //    firstRegistration : lecture seule si non synchronisé / terminé).
        // Le cas DRAFT (reprise éditable) est routé en amont par le scaffold sur
        // `summary.isLocalDraft` → `localDraftResume`.
        detailIntentFactory: (summary) => summary.enrollmentId.isEmpty
            ? EnrollmentDetailIntent.reRegistration(
                enrollmentId: summary.enrollmentId,
                studentId: summary.student.id,
              )
            : EnrollmentDetailIntent(
                origin: EnrollmentDetailOrigin.firstRegistration,
                enrollmentId: summary.enrollmentId,
                studentId: summary.student.id,
                status: summary.status,
              ),
        showEmptyBeforeSearchWhen: (state) =>
            state.summariesQueryType !=
            EnrollmentSummaryQueryType.byAcademicInfo,
        emptyBeforeSearchBuilder: (_, _) =>
            const ReRegistrationEmptyBeforeSearch(),
      ),
    );
  }

  Widget _buildPreviousYearBootstrap(
    BuildContext context,
    Widget Function(BuildContext context, EnrollmentScreenContext ctx) onReady,
  ) {
    return BlocBuilder<
      AcademicYearPreviousContextBloc,
      AcademicYearPreviousContextState
    >(
      builder: (context, academicYearState) {
        final schoolId = context.select(
          (AuthBloc bloc) => bloc.state.user?.schoolId ?? '',
        );

        if (academicYearState.status ==
                AcademicYearPreviousContextLoadStatus.loading ||
            academicYearState.status ==
                AcademicYearPreviousContextLoadStatus.initial) {
          return const Center(
            child: Padding(
              padding: EnrollmentPageLayout.loadingPadding,
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (academicYearState.status !=
                AcademicYearPreviousContextLoadStatus.success ||
            schoolId.isEmpty) {
          return BootstrapContextError(
            onLogout: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
          );
        }

        final isLoading = context.select(
          (EnrollmentLocalListBloc bloc) =>
              bloc.state.summariesStatus == EnrollmentLoadStatus.loading,
        );

        return onReady(
          context,
          EnrollmentScreenContext(
            schoolId: schoolId,
            academicYearId: '',
            isLoading: isLoading,
            onRefreshRequested: _onResetSearch,
            preferredViewMode: _preferredViewMode,
            onSortToggled: _onSortToggled,
            onViewModeChanged: _onViewModeChanged,
            onResetSearchRequested: _onResetSearch,
            onReconnectRequested: _onReconnect,
            onContactAdminRequested: _contactAdmin,
          ),
        );
      },
    );
  }

  Widget _buildAcademicSearchSection(
    BuildContext context,
    EnrollmentScreenContext ctx,
    EnrollmentSearchDispatcher dispatch,
  ) {
    final academicYearState = context
        .read<AcademicYearPreviousContextBloc>()
        .state;
    final academicOptions = ReRegistrationsPageHelpers.buildAcademicOptions(
      academicYearState.context?.schoolLevelGroups ?? const [],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ReRegistrationSearchForm(
          options: academicOptions,
          isLoading: ctx.isLoading,
          dispatch: dispatch,
        ),
        ReRegistrationArrearsFilter(
          previousYearName: academicYearState.context?.academicYear.name,
        ),
      ],
    );
  }

  void _onViewModeChanged(EnrollmentListingViewMode mode) {
    if (_preferredViewMode == mode) {
      return;
    }
    setState(() => _preferredViewMode = mode);
  }

  void _onSortToggled() {
    setState(() {});
  }

  Future<void> _onResetSearch() async {
    context.read<EnrollmentLocalListBloc>().add(
      const LocalListRefreshRequested(),
    );
  }

  void _onReconnect() {
    context.read<AuthBloc>().add(const AuthLogoutRequested());
  }

  Future<void> _contactAdmin() async {
    final uri = Uri(scheme: 'mailto', path: _adminEmail);
    await launchUrl(uri);
  }
}
