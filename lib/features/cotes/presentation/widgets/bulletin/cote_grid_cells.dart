import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_calculator.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_etape_cell.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_row_frame.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_zone_rows.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_note_cell.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_static_cell.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class CoteCourseCells extends StatelessWidget {
  final CoteCourseRow row;
  final CoteGridContext grid;

  const CoteCourseCells({super.key, required this.row, required this.grid});

  @override
  Widget build(BuildContext context) {
    return CoteCourseRowFrame(
      row: row,
      grid: grid,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final column in grid.columns)
            Container(
              width: grid.metrics.widthOf(column),
              alignment: Alignment.center,
              decoration: BoxDecoration(border: coteColumnEdge(column, grid)),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.coteCellHorizontalPadding,
              ),
              child: CoteGridCell(cours: row.cours, column: column, grid: grid),
            ),
        ],
      ),
    );
  }
}

/// La case d'un cours et d'une colonne : une note à saisir, une note close,
/// une moyenne ou un total calculés, ou « — » sans examen.
class CoteGridCell extends StatelessWidget {
  final CoteCours cours;
  final CoteColumn column;
  final CoteGridContext grid;

  const CoteGridCell({
    super.key,
    required this.cours,
    required this.column,
    required this.grid,
  });

  static const _calculator = CoteCalculator();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final height = grid.heights.cell;
    if (column.kind == CoteColumnKind.etape) {
      return CoteEtapeCell(cours: cours, column: column, grid: grid);
    }
    if (!column.isInput) {
      return CoteStudentBuilder(
        studentId: grid.studentId,
        builder: (context, state) {
          final score = _calculator.columnScore(
            studentId: grid.studentId,
            cours: [cours],
            column: column,
            year: grid.year,
            cells: state.cells,
          );
          return CoteStaticCell(
            text: score.maxFilled == 0 ? '—' : formatCentis(score.total),
            height: height,
            background: AppColors.bleuArdoiseSoft,
            ink: score.maxFilled == 0
                ? AppColors.textMuted
                : AppColors.bleuProfond,
            weight: FontWeight.w700,
            semanticLabel: l10n.coteTotalSemantics(
              CoteLabels.columnLong(l10n, grid.classe, column),
              cours.branche,
            ),
          );
        },
      );
    }
    if (!column.appliesTo(cours)) {
      return CoteStaticCell(
        text: '—',
        height: height,
        background: Colors.transparent,
        ink: AppColors.textMuted,
        tooltip: l10n.coteCellNoExam,
      );
    }
    if (!CoteFocusRegistry.isEditable(cours, column)) {
      return _LockedCell(cours: cours, column: column, grid: grid);
    }
    return CoteNoteCell(
      key: grid.cellKey(cours, column),
      cours: cours,
      column: column,
      registry: grid.registry,
      height: height,
      columnLabel: CoteLabels.columnLong(l10n, grid.classe, column),
      enterMove: grid.enterMove,
      headerHeight: grid.rowsTop,
      hintBandHeight: grid.hintBandHeight,
      dense: grid.metrics.dense,
    );
  }
}

/// Une colonne clôturée : lecture seule. Une cote refusée y reste signalée, sa
/// valeur sous les yeux : la saisie ne peut plus la reprendre.
class _LockedCell extends StatelessWidget {
  final CoteCours cours;
  final CoteColumn column;
  final CoteGridContext grid;

  const _LockedCell({
    required this.cours,
    required this.column,
    required this.grid,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CoteStudentBuilder(
      studentId: grid.studentId,
      builder: (context, state) {
        final cell = state.cells.cell(grid.studentId, cours.coursId, column.id);
        final value = cell?.displayedValue;
        final rejected = cell?.isRejected ?? false;
        final score = value == null ? null : toCentis(value);
        final max = column.maxFor(cours) * 100;
        return CoteStaticCell(
          text: CoteLabels.shown(l10n, cell),
          height: grid.heights.cell,
          background: rejected
              ? AppColors.coteInvalidSurface
              : AppColors.coteLockedSurface,
          border: rejected
              ? AppColors.error
              : column.isExamen
              ? AppColors.coteExamBorder
              : AppColors.coteCellBorder,
          ink: rejected
              ? AppColors.error
              : value == null
              ? AppColors.textMuted
              : coteScoreInk(score, max) ??
                    (column.isExamen
                        ? AppColors.coteExamInk
                        : AppColors.bleuProfond),
          mark: rejected ? null : coteScoreMark(score, max),
          weight: FontWeight.w600,
          tooltip: rejected
              ? CoteLabels.rejection(l10n, cell?.rejectionReason)
              : cours.arrete
              ? l10n.coteCellStopped
              : l10n.coteCellLocked,
          semanticLabel: l10n.coteCellSemantics(
            cours.branche,
            CoteLabels.columnLong(l10n, grid.classe, column),
            '${column.maxFor(cours)}',
          ),
        );
      },
    );
  }
}
