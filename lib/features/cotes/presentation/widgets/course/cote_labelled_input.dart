import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_sheet_data.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Hors tableau, aucune colonne ne nomme la case : quand l'étape porte deux
/// notes, chacune dit la sienne.
class CoteLabelledInput extends StatelessWidget {
  final CoteCourseSheetData data;
  final CoteColumn column;
  final Widget child;

  const CoteLabelledInput({
    super.key,
    required this.data,
    required this.column,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (data.inputs.length < 2) return child;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // La case s'annonce déjà par son nom complet.
        ExcludeSemantics(
          child: Text(
            CoteLabels.courseColumn(
              AppLocalizations.of(context)!,
              data.state.classe,
              column,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        child,
      ],
    );
  }
}
