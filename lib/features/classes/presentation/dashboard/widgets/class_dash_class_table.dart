import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/data_table_tone.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_table.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_cycle_style.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_chip.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_split_bar.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_table_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le tableau des classes ; sous 1000, sans Cycle ni Inactifs.
class ClassDashClassTable extends StatelessWidget {
  final ClassDashTable table;

  /// L'effectif qui remplit la barre.
  final int largest;
  final ClassDashSort sort;
  final bool ascending;
  final ValueChanged<ClassDashSort> onSort;
  final ValueChanged<ClassDashRow> onClass;

  const ClassDashClassTable({
    super.key,
    required this.table,
    required this.largest,
    required this.sort,
    required this.ascending,
    required this.onSort,
    required this.onClass,
  });

  static const _tone = DataTableTone(
    header: AppColors.terreCuite,
    headerInk: AppColors.textOnDark,
    headerInkSorted: AppColors.textOnDark,
    zebra: Colors.transparent,
    border: AppColors.border,
  );

  static const _rowPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: AppDimensions.clsDashRowPadV,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final full =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.clsDashTableFullMin;
    final widths = <double?>[
      null,
      if (full) AppDimensions.clsDashColCycle,
      full ? AppDimensions.clsDashColLoad : AppDimensions.clsDashColLoadCompact,
      full
          ? AppDimensions.clsDashColSplit
          : AppDimensions.clsDashColSplitCompact,
      if (full) AppDimensions.clsDashColInactive,
      AppDimensions.clsDashColEye,
    ];
    Widget header(ClassDashSort column, {bool end = false}) =>
        ClassDashSortHeader(
          column: column,
          active: column == sort,
          ascending: ascending,
          alignEnd: end,
          onTap: () => onSort(column),
        );
    return EteeloColumnTable(
      tone: _tone,
      minWidth: full
          ? AppDimensions.clsDashTableMin
          : AppDimensions.clsDashTableCompactMin,
      widths: widths,
      headerPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      headers: [
        l10n.clsDashColClass,
        if (full) l10n.clsDashColCycle,
        l10n.clsDashColLoad,
        l10n.clsDashColSplit,
        if (full) l10n.clsDashInactives,
        '',
      ],
      headerWidgets: {
        0: header(ClassDashSort.name),
        full ? 2 : 1: header(ClassDashSort.load),
        full ? 3 : 2: header(ClassDashSort.split),
        if (full) 4: header(ClassDashSort.inactive, end: true),
      },
      rowCount: table.visible.length,
      row: (context, i) => _row(context, table.visible[i], widths, full),
      footer: _total(l10n, widths, full),
    );
  }

  Widget _row(
    BuildContext context,
    ClassDashRow row,
    List<double?> widths,
    bool full,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloColumnTableRow(
      widths: widths,
      padding: _rowPadding,
      hoverBackground: AppColors.rowHoverWarm,
      focusOutline: AppColors.orDoux,
      onTap: () => onClass(row),
      cells: [
        ClassDashNameCell(row: row),
        if (full)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ClassDashCycleChip(row: row),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
          child: Row(
            children: [
              SizedBox(
                width: MediaQuery.textScalerOf(
                  context,
                ).scale(AppDimensions.clsDashLoadFigure),
                child: Text(
                  formatCount(row.load.total),
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.financeInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Expanded(
                child: ClassDashLoadBar(
                  share: largest == 0 ? 0 : row.load.total / largest,
                  color: ClassDashCycleStyle.of(row.family).tone,
                ),
              ),
            ],
          ),
        ),
        ClassDashSplitCell(load: row.load),
        if (full)
          Text(
            row.inactive == 0 ? l10n.clsDashNone : formatCount(row.inactive),
            semanticsLabel: l10n.clsDashInactiveCount(row.inactive),
            textAlign: TextAlign.end,
            style: AppTypography.titleSmall.copyWith(
              color: row.inactive == 0
                  ? AppColors.textMuted
                  : AppColors.warningInk,
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: EteeloRowEyeButton(
            tooltip: l10n.clsDashSeeClass(row.classroom.name),
            onPressed: () => onClass(row),
            rowIsTarget: true,
          ),
        ),
      ],
    );
  }

  Widget _total(AppLocalizations l10n, List<double?> widths, bool full) {
    final load = ClassDashFigures.loadOf(table.rows);
    final strong = AppTypography.finance.copyWith(
      fontWeight: FontWeight.w700,
      color: AppColors.financeInk,
    );
    return Container(
      color: AppColors.clsDashStat,
      padding: _rowPadding,
      child: EteeloColumns(
        widths: widths,
        cells: [
          Text(l10n.clsDashTotal(table.rows.length), style: strong),
          if (full) const SizedBox.shrink(),
          Text(l10n.clsDashStudentCount(load.total), style: strong),
          ClassDashCounts(load: load),
          if (full)
            Text(
              formatCount(ClassDashFigures.inactiveOf(table.rows)),
              textAlign: TextAlign.end,
              style: strong.copyWith(color: AppColors.warningInk),
            ),
          const SizedBox.shrink(),
        ],
      ),
    );
  }
}
