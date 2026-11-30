import 'package:school_app_flutter/features/enrollment/presentation/widgets/results/first_registration_dossier_filters.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/buttons/primary_action_placement.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_fab.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_fab_location.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_local_list_bloc.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_intent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_origin.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_search_command_handlers.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/first_registration_page_helpers.dart';
import 'package:school_app_flutter/features/enrollment/presentation/contracts/enrollment_listing_view_mode.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_listing_page_contracts.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_current_year_bootstrap_builder.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_listing_page_scaffold.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/first_registration_search_form.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/search_form/search_form_status_options.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/results/enrollment_results_bar.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/suspension/first_registration_suspension.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/student_photo/presentation/widgets/photo_session_button.dart';

class FirstRegistrationPage extends StatefulWidget {
  const FirstRegistrationPage({super.key});

  @override
  State<FirstRegistrationPage> createState() => _FirstRegistrationPageState();
}

class _FirstRegistrationPageState extends State<FirstRegistrationPage> {
  /// Aucun statut imposé à l'ouverture : le listing montre TOUS les dossiers
  /// de l'année. Démarrer sur « En cours » masquait sans le dire les dossiers
  /// complétés — ceux qu'on vient précisément consulter ou corriger.
  String _effectiveStatus = kEnrollmentStatusFilterAll;
  EnrollmentListingViewMode _preferredViewMode = EnrollmentListingViewMode.auto;
  static const String _adminEmail = 'support@school.local';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Grand écran : le bouton inline rendu sous le tableau remplace le FAB.
    final useInlineCreate = primaryActionInPage(context);

    // Ctrl+N : un nouveau dossier, sauf session gelée (comme le bouton).
    return PageActionShortcut(
      action: PageAction.create,
      onInvoke: () => _openNewEnrollment(context),
      isAllowed: () =>
          PermissionGate.allowsAccess(context, kEnrollmentSubmitAccess) &&
          !SessionWriteGate.blocksWritesOf(context),
      child: AppPageBackground(
        width: PageContentWidth.wide,
        scrollable: true,
        // Gel READ_ONLY (ADR-010) : ouvrir un nouveau dossier est une écriture.
        floatingActionButton: useInlineCreate
            ? null
            : _CreateGate(
                child: EteeloFab(
                  label: l10n.firstRegistrationNewEnrollmentAction,
                  icon: Icons.add,
                  onPressed: () => _openNewEnrollment(context),
                ),
              ),
        floatingActionButtonLocation: const EndFloatEdgeOffsetFabLocation(),
        child: FirstRegistrationSuspensionScope(
          child: EnrollmentListingPageScaffold(
            readyKey: 'first-reg-content',
            bootstrapBuilder: (context, onReady) =>
                EnrollmentCurrentYearBootstrapBuilder(
                  status: _effectiveStatus,
                  onReady: (context, screenCtx) => onReady(
                    context,
                    EnrollmentScreenContext(
                      schoolId: screenCtx.schoolId,
                      academicYearId: screenCtx.academicYearId,
                      isLoading: screenCtx.isLoading,
                      onRefreshRequested: screenCtx.onRefreshRequested,
                      preferredViewMode: _preferredViewMode,
                      onSortToggled: _onSortToggled,
                      onViewModeChanged: _onViewModeChanged,
                      onResetSearchRequested: _onResetSearch,
                      onCreateEnrollmentRequested: () =>
                          _openNewEnrollment(context),
                      onReconnectRequested: () {
                        context.read<AuthBloc>().add(
                          const AuthLogoutRequested(),
                        );
                      },
                      onContactAdminRequested: _contactAdmin,
                    ),
                  ),
                ),
            searchSectionBuilder: (context, screenCtx, dispatch) {
              final academicYearState = context
                  .read<AcademicYearContextBloc>()
                  .state;
              final academicOptions =
                  FirstRegistrationPageHelpers.buildAcademicOptions(
                    academicYearState.context?.schoolLevelGroups ?? const [],
                  );

              return FirstRegistrationSearchForm(
                options: academicOptions,
                isLoading: screenCtx.isLoading,
                status: _effectiveStatus,
                dispatch: dispatch,
                onStatusChanged: (newStatus) {
                  setState(() => _effectiveStatus = newStatus);
                },
              );
            },
            onSearchCommand:
                EnrollmentSearchCommandHandlers.dispatchThroughLocalListBloc,
            // Read-your-writes : au retour du détail (brouillon finalisé, dossier
            // abandonné ou simple consultation), on re-lit la base locale — sans
            // quoi la ligne qu'on vient de finaliser resterait affichée avec son
            // ancien badge « Brouillon ».
            onDetailReturned: () => context.read<EnrollmentLocalListBloc>().add(
              const LocalListRefreshRequested(),
            ),
            resultsSummaryBuilder: (context, state, screenCtx) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                EnrollmentResultsBar(
                  count: state.summariesTotalElements,
                  isLoading:
                      state.summariesStatus == EnrollmentLoadStatus.loading,
                  statusLabel: _effectiveStatus,
                  showStatusBadge: true,
                  onRefresh: screenCtx.onRefreshRequested,
                  onViewModeChanged: _onViewModeChanged,
                  currentViewMode: _preferredViewMode,
                  extraActions: const [
                    FirstRegistrationDossierShortcuts(),
                    PhotoSessionButton(),
                    FirstRegistrationSuspensionActions(),
                  ],
                ),
                const FirstRegistrationClassroomBar(),
                const FirstRegistrationSelectionBar(),
              ],
            ),
            detailIntentFactory: (summary) => EnrollmentDetailIntent(
              origin: EnrollmentDetailOrigin.firstRegistration,
              enrollmentId: summary.enrollmentId,
              status: summary.status,
            ),
            resultsFooterBuilder: useInlineCreate
                ? (context, _) => _buildInlineCreateAction(context, l10n)
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildInlineCreateAction(BuildContext context, AppLocalizations l10n) {
    return Align(
      alignment: Alignment.centerRight,
      child: _CreateGate(
        child: EteeloButton.primary(
          label: l10n.firstRegistrationNewEnrollmentAction,
          icon: Icons.add,
          size: EteeloButtonSize.regular,
          fullWidth: false,
          onPressed: () => _openNewEnrollment(context),
        ),
      ),
    );
  }

  void _openNewEnrollment(BuildContext context) {
    // L'intention voyage aussi dans la requête : sans elle, un rechargement
    // de la page relirait `/new` comme une pré-inscription.
    const intent = EnrollmentDetailIntent.newFirstRegistration();
    context.go(intent.toLocation(), extra: intent);
  }

  void _onResetSearch() {
    context.read<EnrollmentLocalListBloc>().add(
      const LocalListRefreshRequested(),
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

  Future<void> _contactAdmin() async {
    final uri = Uri(scheme: 'mailto', path: _adminEmail);
    await launchUrl(uri);
  }
}

/// « Nouvelle inscription » : la liste s'ouvre en lecture (`enrollment.read`),
/// créer exige le droit de pousser un dossier, hors session gelée.
class _CreateGate extends StatelessWidget {
  final Widget child;

  const _CreateGate({required this.child});

  @override
  Widget build(BuildContext context) => PermissionGate.access(
    kEnrollmentSubmitAccess,
    child: SessionWriteGate(child: child),
  );
}
