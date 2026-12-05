import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_calculator.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_zone_rows.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_static_cell.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La moyenne d'une étape en deux notes (« :2 »), calculée à la frappe, en
/// lecture seule. Partielle — une des deux notes manque et compte 0 — elle
/// porte un liseré pointillé et le dit au survol.
class CoteEtapeCell extends StatelessWidget {
  final CoteCours cours;
  final CoteColumn column;
  final CoteGridContext grid;

  const CoteEtapeCell({
    super.key,
    required this.cours,
    required this.column,
    required this.grid,
  });

  static const _calculator = CoteCalculator();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CoteStudentBuilder(
      studentId: grid.studentId,
      builder: (context, state) {
        final etape = _calculator.etape(
          studentId: grid.studentId,
          course: cours,
          column: column,
          cells: state.cells,
        );
        final max = column.maxFor(cours) * 100;
        final partielle = etape?.partielle ?? false;
        return CoteStaticCell(
          text: etape == null ? '—' : formatCentis(etape.centis),
          height: grid.heights.cell,
          background: AppColors.bleuArdoiseSoft,
          ink: etape == null
              ? AppColors.textMuted
              : coteScoreInk(etape.centis, max) ?? AppColors.textMuted,
          decoration: etape == null
              ? TextDecoration.none
              : coteScoreMark(etape.centis, max),
          weight: FontWeight.w700,
          dashedBorder: partielle ? AppColors.bleuArdoise : null,
          tooltip: partielle ? l10n.coteCellEtapePartielle : null,
          semanticLabel: l10n.coteTotalSemantics(
            CoteLabels.columnLong(l10n, grid.classe, column),
            cours.branche,
          ),
        );
      },
    );
  }
}
