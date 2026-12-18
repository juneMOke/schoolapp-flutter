import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/gender.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/gender_segmented_field.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/nationality_catalog.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/nationality_dropdown_field.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_date_field.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_unknown_box.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 1 en modification : les champs de l'étape Identité de
/// l'assistant (nom, post-nom, prénom, naissance, nationalité, « Sexe »,
/// « Ancien élève de l'école »), sur une colonne sous 560 (Q10).
class DossierIdentityForm extends StatefulWidget {
  const DossierIdentityForm({super.key});

  @override
  State<DossierIdentityForm> createState() => _DossierIdentityFormState();
}

class _DossierIdentityFormState extends State<DossierIdentityForm> {
  late final DossierEditCubit _cubit = context.read<DossierEditCubit>();
  late final AssistantIdentity _initial = _cubit.state.identity;
  late final _lastName = TextEditingController(text: _initial.lastName);
  late final _surname = TextEditingController(text: _initial.surname);
  late final _firstName = TextEditingController(text: _initial.firstName);
  late final _birthPlace = TextEditingController(text: _initial.birthPlace);

  @override
  void initState() {
    super.initState();
    // Les champs naissent avec la section : la fermer ne relit plus rien.
    for (final c in [_lastName, _surname, _firstName, _birthPlace]) {
      c.text;
    }
  }

  @override
  void dispose() {
    for (final c in [_lastName, _surname, _firstName, _birthPlace]) {
      c.dispose();
    }
    super.dispose();
  }

  AssistantIdentity get _id => _cubit.state.identity;

  void _texts() => _cubit.updateIdentity(
    _id.copyWith(
      lastName: _lastName.text,
      surname: _surname.text,
      firstName: _firstName.text,
      birthPlace: _birthPlace.text,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<DossierEditCubit, DossierEditState>(
      buildWhen: (a, b) => a.identity != b.identity,
      builder: (context, state) {
        final id = state.identity;
        return WizardFieldsGridScope(
          threeColumnMin: AppBreakpoints.asstFormGridThreeColMin,
          child: WizardFieldsGrid(
            fields: [
              WizardGridField(
                EteeloTextInput(
                  label: l10n.lastName,
                  capitalization: EteeloTextCapitalization.upper,
                  controller: _lastName,
                  required: true,
                  onChanged: (_) => _texts(),
                ),
              ),
              WizardGridField(
                EteeloTextInput(
                  label: l10n.surname,
                  capitalization: EteeloTextCapitalization.upper,
                  controller: _surname,
                  required: true,
                  onChanged: (_) => _texts(),
                ),
              ),
              WizardGridField(
                EteeloTextInput(
                  label: l10n.studentFirstNameOptional,
                  capitalization: EteeloTextCapitalization.upper,
                  controller: _firstName,
                  onChanged: (_) => _texts(),
                ),
              ),
              WizardGridField(
                AssistantDateField(
                  isoValue: id.dateOfBirth,
                  onChanged: (iso) => _cubit.updateIdentity(
                    _id.copyWith(dateOfBirth: () => iso),
                  ),
                  unknown: id.birthDateUnknown,
                  onUnknownChanged: (v) => _cubit.updateIdentity(
                    _id.copyWith(
                      birthDateUnknown: v,
                      dateOfBirth: v ? () => null : null,
                    ),
                  ),
                ),
              ),
              WizardGridField(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    EteeloTextInput(
                      label: l10n.birthPlace,
                      controller: _birthPlace,
                      required: !id.birthPlaceUnknown,
                      readOnly: id.birthPlaceUnknown,
                      placeholder: id.birthPlaceUnknown
                          ? l10n.asstBirthDateToComplete
                          : null,
                      onChanged: (_) => _texts(),
                    ),
                    AssistantUnknownBox(
                      label: l10n.asstBirthPlaceUnknown,
                      value: id.birthPlaceUnknown,
                      onChanged: (v) {
                        if (v) _birthPlace.clear();
                        _cubit.updateIdentity(
                          _id.copyWith(
                            birthPlaceUnknown: v,
                            birthPlace: v ? '' : null,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              WizardGridField(
                NationalityDropdownField(
                  label: l10n.nationality,
                  value: id.nationality,
                  options: NationalityCatalog.withOptionalSelection(
                    id.nationality,
                  ),
                  requiredField: true,
                  onChanged: (v) =>
                      _cubit.updateIdentity(_id.copyWith(nationality: () => v)),
                ),
              ),
              WizardGridField(
                GenderSegmentedField(
                  width: double.infinity,
                  label: l10n.asstSex,
                  selectedGender: switch (id.gender) {
                    'MALE' => Gender.male,
                    'FEMALE' => Gender.female,
                    _ => null,
                  },
                  requiredField: true,
                  helpMessage: l10n.genderHelp,
                  onChanged: (g) => _cubit.updateIdentity(
                    _id.copyWith(
                      gender: () => switch (g) {
                        Gender.male => 'MALE',
                        Gender.female => 'FEMALE',
                        null => null,
                      },
                    ),
                  ),
                ),
                fullWidth: true,
              ),
              WizardGridField(
                _FormerStudentBox(
                  value: id.formerStudent,
                  onChanged: (v) =>
                      _cubit.updateIdentity(_id.copyWith(formerStudent: v)),
                ),
                fullWidth: true,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// « Ancien élève de l'école — déjà scolarisé ici l'an dernier ».
class _FormerStudentBox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _FormerStudentBox({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
          Flexible(
            child: Text.rich(
              TextSpan(
                text: l10n.formerStudentLabel,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
                children: [
                  TextSpan(
                    text: ' ${l10n.asstFormerStudentHint}',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
