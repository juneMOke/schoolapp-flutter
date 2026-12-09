import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_focus.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_inputs.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Au téléphone, un élève par carte (§4.1) : avatar, nom, état, puis la
/// grande case (50 de haut) sur toute la largeur.
class CoteCourseCard extends StatelessWidget {
  final CoteSaisieReady state;
  final CoteCours cours;
  final CoteCourseUnit unit;
  final CoteEleve eleve;
  final CoteCourseEntry row;
  final CoteCourseFocus focus;

  const CoteCourseCard({
    super.key,
    required this.state,
    required this.cours,
    required this.unit,
    required this.eleve,
    required this.row,
    required this.focus,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final inputs = unit.inputsOf(cours);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppDimensions.coteCourseCellRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PersonAvatar(
                firstName: eleve.firstName,
                lastName: eleve.lastName,
                personId: eleve.studentId,
                size: AvatarSize.sm,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: CoteStudentName(
                  eleve: eleve,
                  rangeHint: row.status == CoteRowStatus.invalid
                      ? l10n.coteCourseRangeHint(row.maxCentis ~/ 100)
                      : null,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              CoteCourseRowStatus(row: row),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (final (i, column) in inputs.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: CoteCourseInput(
                    state: state,
                    cours: cours,
                    column: column,
                    eleve: eleve,
                    focus: focus,
                    height: AppDimensions.coteCourseCellHeightPhone,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
