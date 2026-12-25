import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_calculator.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_cells.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_row_frame.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_rubrique.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_zone_rows.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La zone des notes : une ligne par cours, dans l'ordre de Tab.
class CoteGridCenter extends StatelessWidget {
  final CoteGridContext grid;

  const CoteGridCenter({super.key, required this.grid});

  static const _calculator = CoteCalculator();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final heights = grid.heights;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: grid.rowsTop),
        for (final row in grid.rows)
          coteRowReveal(row, switch (row) {
            final CoteRubriqueRow r => CoteRubriqueStrip(
              row: r,
              grid: grid,
              child: r.showsSum ? _bandSums(r) : null,
            ),
            final CoteCourseRow r => CoteCourseCells(row: r, grid: grid),
          }),
        Container(
          height: heights.maxima,
          color: AppColors.blancCasse,
          child: _figures(
            text: (column) => '${_calculator.columnMax(grid.cours, column)}',
            style: coteFigureStyle(
              AppColors.textMutedAa,
              weight: FontWeight.w500,
            ),
            edge: (column) => coteColumnEdge(column, grid),
          ),
        ),
        CoteStudentBuilder(
          studentId: grid.studentId,
          builder: (context, state) => _dark(
            height: heights.total,
            background: AppColors.bleuProfond,
            text: (column) => formatCentis(_sum(state, grid.cours, column)),
            style: coteDarkRowStyle(),
          ),
        ),
        if (grid.showsGroups)
          CoteStudentBuilder(
            studentId: grid.studentId,
            builder: (context, state) => _dark(
              height: heights.percent,
              background: AppColors.bleuArdoise,
              text: (column) => _groupPercent(l10n, state, column),
              style: coteDarkRowStyle().copyWith(color: AppColors.orDoux),
            ),
          ),
      ],
    );
  }

  /// La somme de chaque colonne, dans l'encre du domaine.
  Widget _bandSums(CoteRubriqueRow row) => CoteStudentBuilder(
    studentId: grid.studentId,
    builder: (context, state) => _figures(
      text: (column) =>
          formatCentis(_sum(state, row.rubrique.allCours, column)),
      style: coteFigureStyle(row.tone.ink),
      edge: (column) => coteBandEdge(column, grid),
    ),
  );

  int _sum(
    CoteSaisieReady state,
    Iterable<CoteCours> cours,
    CoteColumn column,
  ) => _calculator.columnSum(
    studentId: grid.studentId,
    cours: cours,
    column: column,
    year: grid.year,
    cells: state.cells,
  );

  String _groupPercent(
    AppLocalizations l10n,
    CoteSaisieReady state,
    CoteColumn column,
  ) {
    if (!column.isGroupTotal) return '';
    final sources = grid.year.where(
      (c) => c.isInput && c.periodeId == column.periodeId,
    );
    final calc = _calculator.calcEleve(
      studentId: grid.studentId,
      cours: grid.cours,
      columns: sources.toList(growable: false),
      cells: state.cells,
    );
    final percent = calc.pct;
    return percent == null ? '—' : l10n.cotePercent(percent);
  }

  Widget _dark({
    required double height,
    required Color background,
    required String Function(CoteColumn) text,
    required TextStyle style,
  }) => Container(
    height: height,
    color: background,
    child: _figures(
      text: text,
      style: style,
      edge: (column) => Border(
        right: BorderSide(
          color: column == grid.columns.last
              ? AppColors.coteTotalRule
              : AppColors.coteTotalRuleSoft,
        ),
      ),
    ),
  );

  /// Un chiffre par colonne, réduit plutôt que coupé.
  Widget _figures({
    required String Function(CoteColumn) text,
    required TextStyle style,
    required Border? Function(CoteColumn) edge,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final column in grid.columns)
        Container(
          width: grid.metrics.widthOf(column),
          alignment: Alignment.center,
          decoration: BoxDecoration(border: edge(column)),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text(column),
              maxLines: 1,
              softWrap: false,
              style: style,
            ),
          ),
        ),
    ],
  );
}
