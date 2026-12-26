import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_row.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les tuiles du bandeau : une par catégorie, et les dossiers à compléter pour
/// qui voit les pièces. Chacune pose son filtre ; active, elle porte une coche
/// et le retire.
class HrFileTiles extends StatelessWidget {
  final StaffFileView view;
  final double width;
  final HrRosterQuery query;
  final ValueChanged<HrCategoryKey> onCategory;
  final VoidCallback onIncomplete;

  const HrFileTiles({
    super.key,
    required this.view,
    required this.width,
    required this.query,
    required this.onCategory,
    required this.onIncomplete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final short = HrWindow.isNarrow(context);
    final incomplete = view.incomplete;
    final tiles = [
      for (final (key, label, accent) in [
        (
          HrCategoryKey.teacher,
          l10n.hrFileTileTeachers,
          AppColors.finDashTileUsd,
        ),
        (
          HrCategoryKey.administrative,
          short
              ? l10n.hrFileTileAdministrativeShort
              : l10n.hrFileTileAdministrative,
          AppColors.orDoux,
        ),
        (
          HrCategoryKey.support,
          short ? l10n.hrFileTileSupportShort : l10n.hrFileTileSupport,
          AppColors.finDashTrendDownInk,
        ),
      ])
        _category(l10n, key, label, accent, short: short),
      if (view.documentsVisible)
        _tile(
          l10n,
          icon: Icons.grid_view_rounded,
          label: short ? l10n.hrDashTileFilesShort : l10n.hrDashTileFiles,
          accent: incomplete == 0
              ? AppColors.finDashTileCdf
              : AppColors.finDashTrendDownInk,
          value: incomplete,
          detail: incomplete == 0
              ? l10n.hrDashTileFilesNone
              : l10n.hrDashTileFilesSome,
          short: short,
          selected: query.incompleteOnly,
          onTap: onIncomplete,
        ),
    ];
    final arriving = DashboardMotion.of(context).figuresMove;
    final perRow = width >= AppBreakpoints.searchUnfoldMin ? tiles.length : 2;
    final gap = short ? AppSpacing.sm : AppSpacing.md;
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += perRow) ...[
          if (i > 0) SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = i; j < i + perRow && j < tiles.length; j++) ...[
                  if (j > i) SizedBox(width: gap),
                  Expanded(
                    child: DashboardArrival(
                      index: j + 1,
                      enabled: arriving,
                      child: tiles[j],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _category(
    AppLocalizations l10n,
    HrCategoryKey key,
    String label,
    Color accent, {
    required bool short,
  }) {
    final rows = view.all
        .where((row) => HrCategoryKey.of(row.member.category) == key)
        .toList();
    return _tile(
      l10n,
      icon: HrPersonnelLabels.categoryIcon(key),
      label: label,
      accent: accent,
      value: rows.length,
      detail: _contracts(l10n, rows),
      short: short,
      selected: query.category == key,
      onTap: () => onCategory(key),
    );
  }

  /// « 2 permanents · 3 vacataires · 2 conventionnés » ; les agents sans
  /// contrat se disent aussi : la somme retombe sur le chiffre. « — » si rien.
  static String _contracts(AppLocalizations l10n, List<StaffFileRow> rows) {
    int of(StaffContractKind? kind) =>
        rows.where((row) => row.kind == kind).length;
    final parts = [
      for (final (kind, text) in [
        (StaffContractKind.permanent, l10n.hrFileCountPermanent),
        (StaffContractKind.vacataire, l10n.hrFileCountVacataire),
        (StaffContractKind.conventionne, l10n.hrFileCountConventionne),
        (null, l10n.hrFileCountNoContract),
      ])
        if (of(kind) case final count when count > 0) text(count),
    ];
    return parts.isEmpty ? '—' : parts.join(' · ');
  }

  Widget _tile(
    AppLocalizations l10n, {
    required IconData icon,
    required String label,
    required Color accent,
    required int value,
    required String detail,
    required bool short,
    required bool selected,
    required VoidCallback onTap,
  }) => BannerTile(
    icon: icon,
    label: label,
    accent: accent,
    values: [BannerTileValue(value, (v) => formatCount(v.round()))],
    detail: detail,
    onTap: onTap,
    headArrow: true,
    pressable: true,
    selected: selected,
    // À l'étroit, un mot coupé en deux se lit moins bien qu'une ellipse.
    labelLines: short ? 1 : 2,
    semanticsLabel: l10n.finDashTileA11y(label, formatCount(value), detail),
  );
}
