import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/collection_view_mode.dart';
import 'package:school_app_flutter/core/components/grid/eteelo_grid_view.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_page_numbers.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_sync_legend.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_roster_table.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_card.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_table.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les agents trouvés, douze par page, en cartes ou en liste, et le pied :
/// légende des pastilles, compte, pages.
class HrFileResults extends StatelessWidget {
  static const int pageSize = 12;

  /// Tous les agents qui passent les filtres, dans l'ordre. Jamais vide.
  final List<StaffFileRow> rows;

  /// L'effectif du fichier, filtres ignorés.
  final int total;
  final bool filtered;
  final CollectionViewMode viewMode;

  /// À partir de 0 ; au-delà de la dernière (liste raccourcie), la dernière.
  final int page;
  final bool showDossier;
  final bool sending;
  final HrRowFlash? flash;
  final bool agentDescending;

  /// Change quand un filtre ou l'ordre change : la cascade se rejoue (M3).
  final Object? replayKey;
  final ValueChanged<StaffFileRow> onOpen;
  final ValueChanged<StaffFileRow> onResend;
  final VoidCallback onAgentSort;
  final ValueChanged<int> onPage;

  const HrFileResults({
    super.key,
    required this.rows,
    required this.total,
    required this.filtered,
    required this.viewMode,
    required this.page,
    required this.showDossier,
    required this.sending,
    required this.flash,
    required this.agentDescending,
    this.replayKey,
    required this.onOpen,
    required this.onResend,
    required this.onAgentSort,
    required this.onPage,
  });

  /// La page montrée pour une page [asked] sur [count] agents.
  static int pageFor(int asked, int count) =>
      asked.clamp(0, (count - 1) ~/ pageSize);

  @override
  Widget build(BuildContext context) {
    final shown = pageFor(page, rows.length);
    final from = shown * pageSize;
    final visible = rows.skip(from).take(pageSize).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (viewMode == CollectionViewMode.grid)
          _grid(visible)
        else
          HrFileTable(
            rows: visible,
            showDossier: showDossier,
            sending: sending,
            flash: flash,
            replayKey: replayKey,
            onOpen: onOpen,
            onResend: onResend,
            onAgentSort: onAgentSort,
            agentDescending: agentDescending,
          ),
        const SizedBox(height: AppSpacing.md),
        _foot(context, visible, shown),
      ],
    );
  }

  Widget _grid(List<StaffFileRow> visible) => EteeloGridView(
    padding: EdgeInsets.zero,
    minItemWidth: AppDimensions.staffCardMinWidth,
    itemCount: visible.length,
    itemBuilder: (context, i) {
      final row = visible[i];
      return ResultsCascade(
        key: ValueKey(row.member.id),
        index: i,
        replayKey: replayKey,
        rise: AppDimensions.listCascadeRise,
        curve: AppMotion.glide,
        child: HrFileCard(
          row: row,
          sending: sending,
          flash: flash?.agentId == row.member.id ? flash : null,
          onOpen: () => onOpen(row),
          onResend: () => onResend(row),
        ),
      );
    },
  );

  Widget _foot(BuildContext context, List<StaffFileRow> visible, int shown) {
    final l10n = AppLocalizations.of(context)!;
    final pages = (rows.length - 1) ~/ pageSize + 1;
    final from = shown * pageSize + 1;
    final String count;
    if (pages > 1) {
      count = l10n.hrDashRange(from, from + visible.length - 1, rows.length);
    } else if (filtered) {
      count = l10n.hrFileFooterFiltered(l10n.hrAgentsCount(rows.length), total);
    } else {
      count = l10n.hrFileFooterAll(total);
    }
    return Wrap(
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
              asPills: true,
              showFailed: visible.any(
                (row) => row.sync == RecordSyncState.failed,
              ),
              showSending:
                  sending &&
                  visible.any((row) => row.sync == RecordSyncState.pending),
            ),
            Semantics(
              liveRegion: true,
              child: Text(
                count,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        if (pages > 1)
          EteeloPageNumbers(
            currentPage: shown + 1,
            totalPages: pages,
            onPageSelected: (number) => onPage(number - 1),
          ),
      ],
    );
  }
}
