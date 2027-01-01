import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_overflow_text.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_row_frame.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_rubrique.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le filet qui sépare les cours des notes, ou du total au téléphone.
const coteCourseEdge = Border(right: BorderSide(color: AppColors.borderStrong));

/// La colonne figée de gauche : les cours et les libellés de pied. Le nom des
/// rubriques est dans la pile de la grille, avec sa cible d'appui.
class CoteGridCourseZone extends StatelessWidget {
  final CoteGridContext grid;

  const CoteGridCourseZone({super.key, required this.grid});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final heights = grid.heights;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // L'en-tête vit dans la pile de la grille, collé au haut de l'écran.
        SizedBox(height: grid.rowsTop),
        for (final row in grid.rows)
          coteRowReveal(row, switch (row) {
            final CoteRubriqueRow r => CoteRubriqueStrip(row: r, grid: grid),
            final CoteCourseRow r => _CourseLabel(row: r, grid: grid),
          }),
        _FootLabel(
          label: l10n.coteMaxima,
          height: heights.maxima,
          background: AppColors.blancCasse,
          ink: AppColors.textMutedAa,
          edge: AppColors.borderStrong,
        ),
        _FootLabel(
          label: l10n.coteTotalObtained,
          height: heights.total,
          background: AppColors.bleuProfond,
          ink: AppColors.textOnDark,
          edge: AppColors.coteTotalRule,
        ),
        if (grid.showsGroups)
          _FootLabel(
            label: l10n.cotePercentRow,
            height: heights.percent,
            background: AppColors.bleuArdoise,
            ink: AppColors.textOnDark,
            edge: AppColors.coteTotalRule,
          ),
      ],
    );
  }
}

/// « Français », et dessous « sur 20 · ex. 40 ».
class _CourseLabel extends StatelessWidget {
  final CoteCourseRow row;
  final CoteGridContext grid;

  const _CourseLabel({required this.row, required this.grid});

  String _scale(AppLocalizations l10n, CoteCours cours) {
    final periodes = {for (final c in grid.columns) c.periodeId};
    final exam = periodes.length == 1
        ? cours.maxExamenFor(periodes.single)
        : cours.maxExamen;
    return exam == 0
        ? l10n.coteCourseScale('${cours.maxJournalier}')
        : l10n.coteCourseScaleExam('${cours.maxJournalier}', '$exam');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CoteCourseRowFrame(
      row: row,
      grid: grid,
      edge: coteCourseEdge,
      padding: const EdgeInsets.only(
        left: AppDimensions.coteGridEdge,
        right: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Container(
            width: AppDimensions.coteCourseMarkWidth,
            height: AppDimensions.coteCourseMarkHeight,
            decoration: BoxDecoration(
              color: row.tone.mark,
              borderRadius: AppRadius.brPill,
            ),
          ),
          const SizedBox(width: AppDimensions.coteCourseMarkGap),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EteeloOverflowText(
                  row.cours.branche,
                  style: AppTypography.coteGridCourse.copyWith(
                    color: AppColors.noirChaud,
                  ),
                ),
                EteeloOverflowText(
                  _scale(l10n, row.cours),
                  style: AppTypography.coteGridScale.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FootLabel extends StatelessWidget {
  final String label;
  final double height;
  final Color background;
  final Color ink;
  final Color edge;

  const _FootLabel({
    required this.label,
    required this.height,
    required this.background,
    required this.ink,
    required this.edge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: background,
        border: Border(right: BorderSide(color: edge)),
      ),
      padding: const EdgeInsets.only(
        left: AppDimensions.coteGridEdge,
        right: AppSpacing.xs,
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.coteGridBand.copyWith(color: ink),
      ),
    );
  }
}
