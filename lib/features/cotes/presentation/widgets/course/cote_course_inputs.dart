import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_sheet_data.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_note_cell.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_cell.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_eleve_name.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La grande case d'une note dans la saisie par cours ; une fois l'étape
/// clôturée, la note seule avec un cadenas (R3).
class CoteCourseInput extends StatelessWidget {
  final CoteCourseSheetData data;
  final CoteColumn column;
  final CoteEleve eleve;
  final double height;
  final TextStyle style;

  /// La hauteur de la barre collée : la case au focus se montre dessous.
  final double stickyHeight;

  const CoteCourseInput({
    super.key,
    required this.data,
    required this.column,
    required this.eleve,
    this.height = AppDimensions.coteCourseCellHeight,
    this.style = AppTypography.titleMedium,
    this.stickyHeight = 0,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cours = data.cours;
    if (!CoteFocusRegistry.isEditable(cours, column)) {
      final cell = data.state.cells.cell(
        eleve.studentId,
        cours.coursId,
        column.id,
      );
      final value = cell?.displayedValue;
      final score = value == null ? null : toCentis(value);
      final max = column.maxFor(cours) * 100;
      final ink = coteScoreInk(score, max) ?? AppColors.bleuProfond;
      return Tooltip(
        message: l10n.coteCellLocked,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                CoteLabels.shown(l10n, cell),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style.copyWith(
                  color: ink,
                  decoration: coteScoreMark(score, max),
                  decorationColor: ink,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(
              Icons.lock_outline,
              size: AppDimensions.resultsFriseIcon,
              color: AppColors.textMutedAa,
            ),
          ],
        ),
      );
    }
    return CoteCourseCell(
      studentId: eleve.studentId,
      coursId: cours.coursId,
      columnId: column.id,
      child: CoteNoteCell(
        key: ValueKey('${eleve.studentId}|${cours.coursId}|${column.id}'),
        cours: cours,
        column: column,
        registry: data.focus.rowOf(eleve.studentId),
        height: height,
        radius: BorderRadius.circular(AppDimensions.coteCourseCellRadius),
        largeStyle: style,
        headerHeight: stickyHeight,
        columnLabel:
            '${CoteLabels.columnLong(l10n, data.state.classe, column)} · ${eleve.displayName}',
        enterMove: CoteMove.down,
      ),
    );
  }
}
