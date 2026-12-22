import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/labels/form_field_label.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_segment_track.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Genre » de l'élève : Masculin / Féminin sur une piste (maquette v2.2).
/// Bleu pour un garçon, bordeaux pour une fille, comme leurs pastilles.
/// Rien n'est choisi d'avance.
class AssistantGenderField extends StatelessWidget {
  /// `MALE`, `FEMALE`, ou `null`.
  final String? value;
  final ValueChanged<String> onChanged;

  const AssistantGenderField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormFieldLabel(
          matchesInputLabel: true,
          label: l10n.gender,
          requiredField: true,
          helpMessage: '',
        ),
        const SizedBox(height: AppSpacing.tight),
        AssistantSegmentTrack<String>(
          options: [
            AssistantSegment(
              value: 'MALE',
              label: l10n.genderMale,
              icon: Icons.male_rounded,
              tone: AppColors.bleuArdoise,
            ),
            AssistantSegment(
              value: 'FEMALE',
              label: l10n.genderFemale,
              icon: Icons.female_rounded,
              tone: AppColors.enrollmentStatsFemale,
            ),
          ],
          value: value,
          tone: AppColors.bleuArdoise,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
