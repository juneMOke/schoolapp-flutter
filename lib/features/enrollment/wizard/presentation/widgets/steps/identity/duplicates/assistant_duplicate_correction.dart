import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/labels/field_requirement_tag.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/assistant_gender_field.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_date_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Corriger ce dossier » (R6, contrat §4a) : la correction en place de
/// l'identité du dossier retrouvé.
class AssistantDuplicateCorrection extends StatefulWidget {
  final EnrollmentDuplicateCandidate candidate;
  final VoidCallback onCancel;
  final Future<bool> Function(AssistantIdentity identity) onSave;

  const AssistantDuplicateCorrection({
    super.key,
    required this.candidate,
    required this.onCancel,
    required this.onSave,
  });

  @override
  State<AssistantDuplicateCorrection> createState() =>
      _AssistantDuplicateCorrectionState();
}

class _AssistantDuplicateCorrectionState
    extends State<AssistantDuplicateCorrection> {
  late final _id = widget.candidate.identity;
  late final _last = TextEditingController(text: _id.lastName);
  late final _surname = TextEditingController(text: _id.surname);
  late final _first = TextEditingController(text: _id.firstName);
  late String? _date = _id.dateOfBirth.trim().isEmpty
      ? null
      : _id.dateOfBirth.split('T').first;
  late String? _gender = widget.candidate.details?.gender;
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    for (final c in [_last, _surname, _first]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _last.text.trim().isEmpty || _surname.text.trim().isEmpty) {
      return;
    }
    setState(() => _saving = true);
    final ok = await widget.onSave(
      AssistantIdentity(
        lastName: _last.text.trim(),
        surname: _surname.text.trim(),
        firstName: _first.text.trim(),
        dateOfBirth: _date,
        gender: _gender,
      ),
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _failed = !ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final matricule = widget.candidate.details?.matriculationNumber ?? '—';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.asstDupCorrectTitle(matricule),
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        FieldRequirementTags(
          child: WizardFieldsGridScope(
            threeColumnMin: AppBreakpoints.asstDupFixThreeColMin,
            child: WizardFieldsGrid(
              maxColumns: 3,
              fields: [
                WizardGridField(
                  EteeloTextInput(
                    label: l10n.lastName,
                    capitalization: EteeloTextCapitalization.upper,
                    controller: _last,
                    required: true,
                  ),
                ),
                WizardGridField(
                  EteeloTextInput(
                    label: l10n.surname,
                    capitalization: EteeloTextCapitalization.upper,
                    controller: _surname,
                    required: true,
                  ),
                ),
                WizardGridField(
                  EteeloTextInput(
                    label: l10n.firstName,
                    capitalization: EteeloTextCapitalization.upper,
                    controller: _first,
                  ),
                ),
                WizardGridField(
                  AssistantDateField(
                    isoValue: _date,
                    requiredField: false,
                    onChanged: (iso) => _date = iso,
                  ),
                ),
                WizardGridField(
                  AssistantGenderField(
                    value: _gender,
                    onChanged: (g) => setState(() => _gender = g),
                  ),
                  // À côté de la date (maquette 17).
                  span: 2,
                ),
              ],
            ),
          ),
        ),
        if (_failed)
          Text(
            l10n.asstDupCorrectFailed,
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            EteeloButton.secondary(
              label: l10n.cancel,
              fullWidth: false,
              onPressed: _saving ? null : widget.onCancel,
            ),
            EteeloButton.navy(
              label: l10n.asstDupSaveCorrection,
              icon: Icons.check_rounded,
              fullWidth: false,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ],
    );
  }
}
