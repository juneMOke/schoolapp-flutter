import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_cells.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_context.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les rangs de cases d'un cours au téléphone : un groupe ne partage pas son
/// rang avec le suivant, et aucun rang ne dépasse quatre cases.
List<List<CoteColumn>> cotePhoneCellRows(List<CoteColumn> columns) {
  final rows = <List<CoteColumn>>[];
  for (final column in columns) {
    final current = rows.lastOrNull;
    if (current == null ||
        current.length == AppDimensions.cotePhoneCellsPerRow ||
        current.first.periodeId != column.periodeId) {
      rows.add([column]);
    } else {
      current.add(column);
    }
  }
  return rows;
}

/// Les cases de chaque cours sous son nom, à placer dans la pile de la grille
/// (Q8 : au téléphone, on saisit aussi par élève).
List<Widget> cotePhoneCells(CoteGridContext grid) {
  final cells = <Widget>[];
  final heights = grid.heights;
  var top = grid.rowsTop;
  for (final row in grid.rows) {
    if (row is CoteCourseRow) {
      cells.add(
        Positioned(
          key: ValueKey('cases|${row.id}'),
          top: top + heights.courseHead - AppDimensions.coteRule,
          left: AppDimensions.coteGridEdge,
          right: AppDimensions.coteGridEdge,
          child: _PhoneCells(cours: row.cours, grid: grid),
        ),
      );
    }
    top += heights.of(row);
  }
  return cells;
}

class _PhoneCells extends StatelessWidget {
  final CoteCours cours;
  final CoteGridContext grid;

  const _PhoneCells({required this.cours, required this.grid});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final heights = grid.heights;
    final year = grid.hasGroupTotals;
    return Column(
      children: [
        for (final columns in cotePhoneCellRows(grid.columns))
          SizedBox(
            height: heights.phoneCellRow,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, column) in columns.indexed) ...[
                  if (i > 0)
                    const SizedBox(width: AppDimensions.cotePhoneCellsGap),
                  Expanded(
                    child: Column(
                      children: [
                        SizedBox(
                          height:
                              AppDimensions.cotePhoneCellCaption *
                              heights.scale,
                          // La case dit déjà sa colonne au lecteur d'écran.
                          child: ExcludeSemantics(
                            child: Text(
                              year
                                  ? CoteLabels.columnChip(
                                      l10n,
                                      grid.classe.decoupage,
                                      column,
                                    )
                                  : CoteLabels.columnShort(
                                      l10n,
                                      grid.classe.decoupage,
                                      column,
                                    ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.coteGridScale.copyWith(
                                color: column.isExamen
                                    ? AppColors.coteExamInk
                                    : AppColors.textMutedAa,
                              ),
                            ),
                          ),
                        ),
                        CoteGridCell(cours: cours, column: column, grid: grid),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
