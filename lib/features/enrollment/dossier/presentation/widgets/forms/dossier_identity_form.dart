import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/labels/field_requirement_tag.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/assistant_gender_field.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/nationality_catalog.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/nationality_dropdown_field.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_date_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 1 en modification : les champs de l'étape Identité de
/// l'assistant (nom, post-nom, prénom, naissance, nationalité, genre), sur une
/// colonne sous 560 (Q10). « Ancien élève » se dit dans la scolarité.
class DossierIdentityForm extends StatefulWidget {
  const DossierIdentityForm({super.key});

  @override
  State<DossierIdentityForm> createState() => _DossierIdentityFormState();
}

class _DossierIdentityFormState extends State<DossierIdentityForm> {
  late final DossierEditCubit _cubit = context.read<DossierEditCubit>();
  late final AssistantIdentity _initial = _cubit.state.identity;
  // R17 : nom, post-nom et prénom paraissent en capitales dès l'ouverture, comme
  // la frappe les écrit ; l'état ne change qu'à la première frappe (aucune
  // modification fantôme à la sortie).
  late final _lastName = TextEditingController(
    text: _initial.lastName.toUpperCase(),
  );
  late final _surname = TextEditingController(
    text: _initial.surname.toUpperCase(),
  );
  late final _firstName = TextEditingController(
    text: _initial.firstName.toUpperCase(),
  );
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
        return FieldRequirementTags(
          child: WizardFieldsGridScope(
            threeColumnMin: AppBreakpoints.asstFormGridThreeColMin,
            child: WizardFieldsGrid(
              fields: [
                WizardGridField(
                  EteeloTextInput(
                    label: l10n.lastName,
                    capitalization: EteeloTextCapitalization.upper,
                    controller: _lastName,
                    placeholder: l10n.asstPlaceholderLastName,
                    required: true,
                    onChanged: (_) => _texts(),
                  ),
                ),
                WizardGridField(
                  EteeloTextInput(
                    label: l10n.surname,
                    capitalization: EteeloTextCapitalization.upper,
                    controller: _surname,
                    placeholder: l10n.asstPlaceholderSurname,
                    required: true,
                    onChanged: (_) => _texts(),
                  ),
                ),
                WizardGridField(
                  EteeloTextInput(
                    label: l10n.firstName,
                    capitalization: EteeloTextCapitalization.upper,
                    controller: _firstName,
                    placeholder: l10n.asstPlaceholderFirstName,
                    onChanged: (_) => _texts(),
                  ),
                ),
                // R16 : l'état civil est facultatif ; un champ vide vaut
                // « inconnu » (plus de case à cocher), et reste un manque.
                WizardGridField(
                  AssistantDateField(
                    isoValue: id.dateOfBirth,
                    requiredField: false,
                    onChanged: (iso) => _cubit.updateIdentity(
                      _id.copyWith(dateOfBirth: () => iso),
                    ),
                  ),
                ),
                WizardGridField(
                  EteeloTextInput(
                    label: l10n.birthPlace,
                    controller: _birthPlace,
                    placeholder: l10n.asstPlaceholderBirthPlace,
                    onChanged: (_) => _texts(),
                  ),
                ),
                WizardGridField(
                  NationalityDropdownField(
                    label: l10n.nationality,
                    value: id.nationality,
                    options: NationalityCatalog.withOptionalSelection(
                      id.nationality,
                    ),
                    onChanged: (v) => _cubit.updateIdentity(
                      _id.copyWith(nationality: () => v),
                    ),
                  ),
                ),
                WizardGridField(
                  AssistantGenderField(
                    value: id.gender,
                    onChanged: (g) =>
                        _cubit.updateIdentity(_id.copyWith(gender: () => g)),
                  ),
                  fullWidth: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
