import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_sheet_data.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_inputs.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_row.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_labelled_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_row_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_statut_buttons.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Toute la liste » au téléphone : un élève, sa case et Abs · Disp dessous.
class CoteCourseCard extends StatelessWidget {
  final CoteCourseSheetData data;
  final CoteEleve eleve;
  final double stickyHeight;

  const CoteCourseCard({
    super.key,
    required this.data,
    required this.eleve,
    this.stickyHeight = 0,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            PersonAvatar(
              firstName: eleve.firstName,
              lastName: eleve.lastName,
              personId: eleve.studentId,
              size: AvatarSize.md,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: CoteStudentName(
                eleve: eleve,
                detail: data.reminder(AppLocalizations.of(context)!, eleve),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final column in data.inputs) ...[
              Expanded(
                child: CoteLabelledInput(
                  data: data,
                  column: column,
                  child: CoteCourseInput(
                    data: data,
                    column: column,
                    eleve: eleve,
                    height: AppDimensions.coteCourseCellHeightPhone,
                    stickyHeight: stickyHeight,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            if (!data.locked) CoteStatutButtons(data: data, eleve: eleve),
          ],
        ),
        if (CoteRowState.speaks(data, eleve)) ...[
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CoteRowState(data: data, eleve: eleve),
          ),
        ],
      ],
    ),
  );
}

/// Le cadre blanc d'une liste ou d'une carte de saisie.
BoxDecoration coteCardDecoration() => BoxDecoration(
  color: AppColors.surfaceRaised,
  borderRadius: BorderRadius.circular(AppDimensions.coteCardRadius),
  border: Border.all(color: AppColors.border),
);
