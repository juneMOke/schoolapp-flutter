import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_focus.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_note_cell.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_static_cell.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_cell.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La grande case d'une note dans la saisie par cours (44 de haut, 50 au
/// téléphone) : pointillée si vide, rouge hors barème, grise une fois
/// l'étape clôturée ; « — » pour un cours qui n'a pas cette note.
class CoteCourseInput extends StatelessWidget {
  final CoteSaisieReady state;
  final CoteCours cours;
  final CoteColumn column;
  final CoteEleve eleve;
  final CoteCourseFocus focus;
  final double height;

  const CoteCourseInput({
    super.key,
    required this.state,
    required this.cours,
    required this.column,
    required this.eleve,
    required this.focus,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final radius = BorderRadius.circular(AppDimensions.coteCourseCellRadius);
    if (!column.appliesTo(cours)) {
      return CoteStaticCell(
        text: '—',
        height: height,
        background: Colors.transparent,
        ink: AppColors.textMuted,
        tooltip: l10n.coteCourseNotApplicable,
      );
    }
    if (!CoteFocusRegistry.isEditable(cours, column)) {
      final value = state.cells
          .cell(eleve.studentId, cours.coursId, column.id)
          ?.displayedValue;
      return CoteStaticCell(
        text: value == null ? '—' : formatCote(value),
        height: height,
        tooltip: l10n.coteCellLocked,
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
        registry: focus.rowOf(eleve.studentId),
        height: height,
        radius: radius,
        largeStyle: AppTypography.titleLarge,
        columnLabel:
            '${CoteLabels.columnLong(l10n, state.classe, column)} · ${eleve.fullName}',
        enterMove: CoteMove.down,
      ),
    );
  }
}
