import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_state.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_roster_table.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_banner.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_network_pill.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_results.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_states.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_toolbar.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_row.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le contenu du Fichier : bandeau, barre de filtres, puis les agents — ou
/// l'attente, le vide, l'échec.
class HrFileBody extends StatelessWidget {
  final HrPersonnelState state;
  final double width;

  /// L'état du réseau et des envois ; `null` : inconnu de cet écran.
  final SyncStatus? network;
  final HrRowFlash? flash;
  final Key resultsKey;
  final ValueChanged<StaffFileRow> onOpen;

  /// Une fiche neuve, préremplie des mots reçus.
  final ValueChanged<String> onCreate;
  final ValueChanged<StaffFileRow> onResend;
  final ValueChanged<int> onPage;

  const HrFileBody({
    super.key,
    required this.state,
    required this.width,
    required this.network,
    required this.flash,
    required this.resultsKey,
    required this.onOpen,
    required this.onCreate,
    required this.onResend,
    required this.onPage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPersonnelCubit>();
    final documentsVisible = PermissionGate.allows(context, const [
      Perm.hrDocumentRead,
    ]);
    // « Dossier incomplet » venu de l'adresse : sans droit sur les pièces, il
    // ne filtrerait rien. Il sort de la question, donc aussi de la puce, du
    // compte et du pied.
    final query = documentsVisible
        ? state.query
        : state.query.withIncompleteOnly(value: false);
    final loading = state.status == HrPersonnelStatus.loading;
    final view = state.status == HrPersonnelStatus.ready
        ? StaffFileView.build(
            state.snapshot,
            query: StaffFileQuery.none,
            today: state.today,
            documentsVisible: documentsVisible,
          )
        : null;
    // Jamais descendu et rien de saisi ici : ce n'est pas un fichier vide,
    // c'est un fichier qu'on n'a pas. Créer reste possible.
    final neverReceived =
        view != null && view.isFileEmpty && !state.snapshot.hasEverSynced;
    final failure = neverReceived
        ? const NetworkFailure('Fichier du personnel jamais téléchargé')
        : state.status == HrPersonnelStatus.failure
        ? state.failure
        : null;
    final failed = neverReceived || state.status == HrPersonnelStatus.failure;
    final file = failed ? null : view;
    final pending =
        view?.all.where((row) => row.sync != RecordSyncState.synced).length ??
        0;

    final failedSends =
        view?.all.where((row) => row.sync == RecordSyncState.failed).length ??
        0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (file != null && !state.snapshot.hasEverSynced) ...[
          EteeloNotice.warning(l10n.staffFileNotYetSynced),
          const SizedBox(height: AppSpacing.md),
        ],
        DashboardArrival(
          index: 0,
          child: HrFileBanner(
            view: file,
            width: width,
            query: query,
            network: network == null
                ? null
                : HrFileNetworkPill(
                    online: network != SyncStatus.offline,
                    pending: pending,
                    failed: failedSends,
                    selected: query.unsentOnly,
                    onTap: () => cubit.setUnsentOnly(value: !query.unsentOnly),
                  ),
            showContracts: loading || (file != null && !file.isFileEmpty),
            // Une base illisible n'accepte pas non plus d'écriture.
            onCreate: state.status == HrPersonnelStatus.failure
                ? null
                : () => onCreate(''),
            onCategory: cubit.toggleCategory,
            onIncomplete: () =>
                cubit.setIncompleteOnly(value: !query.incompleteOnly),
            onContract: cubit.setContract,
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        if (!failed) ...[
          HrFileToolbar(
            query: query,
            viewMode: state.viewMode,
            hasUnknownCategory:
                file?.all.any((row) => row.member.category == null) ?? false,
            onText: cubit.setText,
            onCategory: cubit.setCategory,
            onViewMode: cubit.setViewMode,
            onClearIncomplete: () => cubit.setIncompleteOnly(value: false),
            onClearUnsent: () => cubit.setUnsentOnly(value: false),
            onClearAll: cubit.clearFilters,
          ),
          SizedBox(key: resultsKey, height: AppSpacing.lg),
        ],
        // Le contenu d'un affichage monte de 12 px.
        EteeloEntrance(
          key: ValueKey((state.status, state.viewMode)),
          index: 0,
          duration: AppMotion.tabContent,
          offsetY: AppDimensions.tabContentRise,
          curve: AppMotion.glide,
          child: failed
              ? HrFileErrorState(
                  failure: failure,
                  onRetry: cubit.load,
                  onReconnect: () =>
                      context.read<AuthBloc>().add(const AuthLogoutRequested()),
                )
              : file == null
              ? HrFileSkeleton(viewMode: state.viewMode)
              : _agents(cubit, file, query),
        ),
      ],
    );
  }

  Widget _agents(
    HrPersonnelCubit cubit,
    StaffFileView file,
    HrRosterQuery query,
  ) {
    if (file.isFileEmpty) return HrFileEmpty(onCreate: () => onCreate(''));
    final rows = query.apply(file.all, today: state.today);
    if (rows.isEmpty) {
      return HrFileNoMatch(
        text: query.text,
        onClear: cubit.clearFilters,
        onCreate: () => onCreate(query.text),
      );
    }
    return HrFileResults(
      rows: rows,
      total: file.all.length,
      filtered: query.isFiltering,
      viewMode: state.viewMode,
      page: state.page,
      showDossier: file.documentsVisible,
      sending: network == SyncStatus.syncing,
      flash: flash,
      // Une frappe ne rejoue pas l'arrivée : la liste clignoterait à chaque
      // lettre.
      replayKey: query.withText(''),
      agentDescending: query.sort == HrRosterSort.nameDescending,
      onOpen: onOpen,
      onResend: onResend,
      onAgentSort: cubit.toggleNameOrder,
      onPage: onPage,
    );
  }
}
