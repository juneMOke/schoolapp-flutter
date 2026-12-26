import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_page_numbers.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_member_row.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/dashboard/hr_staff_members_state.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_sync_legend.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_dash_tiles.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_roster_filters.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_roster_table.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dashboard/hr_staff_list_report_button.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/states/hr_dashboard_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet « Qui sont-ils » : la liste nominative, filtrée, triée et découpée
/// à la source, imprimable telle qu'affichée.
class HrRosterPanel extends StatelessWidget {
  final HrStaffMembersState members;
  final HrStaffStats stats;
  final RecordSyncState? Function(String id) syncOf;
  final HrRowFlash? flash;
  final ValueChanged<String> onText;
  final HrDashAsk onAsk;
  final ValueChanged<HrStaffMemberRow> onOpen;

  /// À partir de 0.
  final ValueChanged<int> onPage;
  final VoidCallback onRetry;

  const HrRosterPanel({
    super.key,
    required this.members,
    required this.stats,
    required this.syncOf,
    required this.flash,
    required this.onText,
    required this.onAsk,
    required this.onOpen,
    required this.onPage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final page = members.page;
    final scope = HrPersonnelLabels.scope(l10n, members.query);
    // Le PDF n'imprime que la liste à l'écran : pas pendant une lecture ni une
    // recherche en cours de frappe, et jamais une liste de la tablette.
    final printable =
        page != null &&
            page.totalElements > 0 &&
            stats.source == HrDashboardSource.server &&
            members.status == HrStaffMembersStatus.ready &&
            members.answered == members.query
        ? members.answered
        : null;
    return ResultsPanel(
      icon: Icons.groups_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finFeesIconBlueSoft,
      title: l10n.hrRosterTitle,
      subtitle: page == null
          ? scope
          : l10n.hrJoin(l10n.hrAgentsCount(page.totalElements), scope),
      action: HrStaffListReportButton(
        query: printable,
        count: page?.totalElements ?? 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          HrRosterFilters(
            query: members.query,
            stats: stats,
            onText: onText,
            onAsk: onAsk,
          ),
          ..._results(l10n),
        ],
      ),
    );
  }

  List<Widget> _results(AppLocalizations l10n) {
    final page = members.page;
    if (members.status == HrStaffMembersStatus.failure) {
      return [
        HrDashboardResultsErrorState(
          failure: members.failure,
          onRetry: onRetry,
        ),
      ];
    }
    if (page == null) {
      return [
        EteeloListSkeleton(rowCount: 6, semanticsLabel: l10n.hrRosterLoading),
      ];
    }
    if (page.items.isEmpty) {
      return [
        EteeloEmptyResult(
          label: l10n.hrRosterEmptyTitle,
          description: l10n.hrRosterEmptyMessage(
            HrPersonnelLabels.scope(l10n, members.query, quoted: false),
          ),
          medallionIcon: Icons.search_rounded,
          fullWidthCard: true,
          primaryAction: EteeloButton.secondary(
            label: l10n.hrRosterShowAll,
            icon: Icons.close,
            onPressed: () => onAsk(members.query.cleared()),
            fullWidth: false,
          ),
        ),
      ];
    }
    final loading = members.status == HrStaffMembersStatus.loading;
    final from = page.page * page.size + 1;
    return [
      Opacity(
        opacity: loading ? AppDimensions.finDashJournalFadedOpacity : 1,
        child: HrRosterTable(
          rows: page.items,
          syncOf: syncOf,
          flash: flash,
          onOpen: onOpen,
        ),
      ),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              HrSyncLegend(
                showFailed: page.items.any(
                  (row) => syncOf(row.id) == RecordSyncState.failed,
                ),
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.hrDashRange(
                    from,
                    from + page.items.length - 1,
                    page.totalElements,
                  ),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (page.totalPages > 1)
            EteeloPageNumbers(
              currentPage: page.page + 1,
              totalPages: page.totalPages,
              enabled: !loading,
              onPageSelected: (p) => onPage(p - 1),
            ),
        ],
      ),
    ];
  }
}
