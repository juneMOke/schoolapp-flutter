import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_member_row.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/dashboard/hr_staff_members_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/dashboard/hr_staff_stats_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_dash_overview.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_dash_tiles.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_roster_panel.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_roster_table.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/states/hr_dashboard_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sous le bandeau : l'onglet choisi, ou l'attente, l'échec, le fichier vide.
class HrDashBody extends StatelessWidget {
  final HrStaffStatsState stats;
  final double width;
  final bool listShown;
  final int pending;
  final RecordSyncState? Function(String id) syncOf;
  final HrRowFlash? flash;
  final HrDashAsk onAsk;

  /// Un panneau ouvre la liste sur son critère, et y remonte.
  final HrDashAsk onOpenList;
  final ValueChanged<HrStaffMemberRow> onOpen;
  final VoidCallback onCreate;
  final VoidCallback onRetry;

  const HrDashBody({
    super.key,
    required this.stats,
    required this.width,
    required this.listShown,
    required this.pending,
    required this.syncOf,
    required this.flash,
    required this.onAsk,
    required this.onOpenList,
    required this.onOpen,
    required this.onCreate,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final figures = stats.stats;
    if (figures == null) {
      return stats.status == HrStaffStatsStatus.failure
          ? HrDashboardResultsErrorState(
              failure: stats.failure,
              onRetry: onRetry,
            )
          : HrDashOverviewSkeleton(width: width);
    }
    if (figures.headcount == 0) return _empty(context);
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (figures.source == HrDashboardSource.tablet) ...[
          DashboardOfflineNote(message: l10n.hrDashTablet),
          const SizedBox(height: AppSpacing.md),
        ],
        if (listShown)
          _roster(figures)
        else
          HrDashOverview(stats: figures, width: width, onAsk: onOpenList),
      ],
    );
  }

  Widget _roster(HrStaffStats figures) =>
      BlocBuilder<HrStaffMembersCubit, HrStaffMembersState>(
        builder: (context, state) {
          final members = context.read<HrStaffMembersCubit>();
          return HrRosterPanel(
            members: state,
            stats: figures,
            syncOf: syncOf,
            flash: flash,
            onText: members.setText,
            onAsk: onAsk,
            onOpen: onOpen,
            onPage: members.pageChanged,
            onRetry: members.retry,
          );
        },
      );

  Widget _empty(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Des agents saisis ici, pas encore reçus : le fichier n'est vide que pour
    // le serveur, et proposer d'en ajouter un inviterait au doublon.
    if (pending > 0) {
      return EteeloEmptyResult(
        label: l10n.hrDashboardPendingOnlyTitle,
        description: l10n.hrDashboardPendingOnlyMessage,
        medallionIcon: Icons.cloud_upload_outlined,
        fullWidthCard: true,
      );
    }
    return EteeloEmptyResult(
      label: l10n.hrDashboardEmptyTitle,
      description: l10n.hrDashboardEmptyMessage,
      medallionIcon: Icons.groups_outlined,
      fullWidthCard: true,
      primaryAction: PermissionGate.access(
        kStaffWriteAccess,
        child: EteeloButton.primary(
          label: l10n.hrDashboardEmptyAction,
          icon: Icons.person_add_alt,
          onPressed: onCreate,
          fullWidth: false,
        ),
      ),
    );
  }
}
