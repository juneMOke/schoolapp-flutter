import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_unknown_box.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/gender.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/gender_segmented_field.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/identity_photo_layout.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/nationality_catalog.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/nationality_dropdown_field.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_identity.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_step_hooks.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/assistant_returning_box.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_date_field.dart';
import 'package:school_app_flutter/features/student_photo/presentation/widgets/photo_slot.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 1 · Identité (D3, R2) : champs v1, date tapée ou choisie (Q4),
/// « Sexe » (Q10), case « Ancien élève ». Chaque frappe part au cubit, qui
/// garde le brouillon (R3).
class AssistantIdentityStep extends StatefulWidget {
  final AssistantStepHooks hooks;

  const AssistantIdentityStep({super.key, required this.hooks});

  @override
  State<AssistantIdentityStep> createState() => _AssistantIdentityStepState();
}

class _AssistantIdentityStepState extends State<AssistantIdentityStep> {
  late final AssistantCubit _cubit;
  late final TextEditingController _lastName;
  late final TextEditingController _surname;
  late final TextEditingController _firstName;
  late final TextEditingController _birthPlace;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<AssistantCubit>();
    final initial = _cubit.state.form.identity;
    _lastName = TextEditingController(text: initial.lastName);
    _surname = TextEditingController(text: initial.surname);
    _firstName = TextEditingController(text: initial.firstName);
    _birthPlace = TextEditingController(text: initial.birthPlace);
    widget.hooks.register(_beforeNext);
  }

  /// R5 / R19 : un élève qui revient ne devient jamais un deuxième élève.
  /// La sonde en ligne a la main : son encadré attend une réponse. Hors ligne
  /// ou en échec, la sonde locale v1 (élèves de l'école, cohorte de l'an
  /// dernier) prend le relais. Rien après un rattachement, ni après « ce
  /// n'est pas le même élève » ; une identité incomplète passe sans sonde.
  Future<bool> _beforeNext() async {
    final blocking = AssistantValidation.issuesOf(
      AssistantStep.identity,
      _cubit.state.form,
    );
    if (blocking.isNotEmpty) return true;
    if (_cubit.state.returning.attached != null) return true;
    if (await _cubit.settleReturning()) return false;
    if (!mounted) return false;
    final s = _cubit.state;
    if (s.returning.dismissed.isNotEmpty) return true;
    final id = s.form.identity;
    return widget.hooks.duplicates.allowIdentity(
      context: context,
      typed: EnrollmentIdentity(
        lastName: id.lastName,
        firstName: id.firstName,
        surname: id.surname,
        dateOfBirth: id.dateOfBirth ?? '',
      ),
      studentId: s.studentId,
      enrollmentId: s.enrollmentId,
      academicYearId: s.academicYearId,
    );
  }

  /// Un rattachement remplace l'identité saisie : les champs la reprennent.
  void _resync(AssistantState state) {
    final id = state.form.identity;
    for (final (c, v) in [
      (_lastName, id.lastName),
      (_surname, id.surname),
      (_firstName, id.firstName),
      (_birthPlace, id.birthPlace),
    ]) {
      if (c.text != v) c.text = v;
    }
  }

  @override
  void dispose() {
    widget.hooks.unregister(_beforeNext);
    for (final c in [_lastName, _surname, _firstName, _birthPlace]) {
      c.dispose();
    }
    super.dispose();
  }

  AssistantIdentity get _id => _cubit.state.form.identity;

  void _birthPlaceUnknown(bool unknown) {
    if (unknown) _birthPlace.clear();
    _cubit.updateIdentity(
      _id.copyWith(birthPlaceUnknown: unknown, birthPlace: unknown ? '' : null),
    );
  }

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
    return BlocConsumer<AssistantCubit, AssistantState>(
      listenWhen: (a, b) => a.returning.attached != b.returning.attached,
      listener: (_, state) => _resync(state),
      buildWhen: (a, b) =>
          a.form.identity != b.form.identity ||
          a.issues != b.issues ||
          a.studentId != b.studentId,
      builder: (context, state) {
        final id = state.form.identity;
        final issues = state.issues;
        String? err(AssistantIssue issue, String word) =>
            issues.contains(issue) ? l10n.asstMissing(word) : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AssistantReturningBox(),
            IdentityPhotoLayout(
              photo: PhotoSlot(
                key: ValueKey(state.studentId),
                studentId: state.studentId,
                studentName: [
                  id.lastName,
                  id.surname,
                  id.firstName,
                ].where((p) => p.trim().isNotEmpty).join(' '),
              ),
              fields: WizardFieldsGrid(
                fields: [
                  WizardGridField(
                    EteeloTextInput(
                      label: l10n.lastName,
                      capitalization: EteeloTextCapitalization.upper,
                      controller: _lastName,
                      required: true,
                      autofocus: id.isBlank,
                      errorText: err(
                        AssistantIssue.lastName,
                        l10n.asstMissingLastName,
                      ),
                      onChanged: (_) => _texts(),
                    ),
                  ),
                  WizardGridField(
                    EteeloTextInput(
                      label: l10n.surname,
                      capitalization: EteeloTextCapitalization.upper,
                      controller: _surname,
                      required: true,
                      errorText: err(
                        AssistantIssue.surname,
                        l10n.asstMissingSurname,
                      ),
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
                      errorText: err(
                        AssistantIssue.dateOfBirth,
                        l10n.asstMissingDateOfBirth,
                      ),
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
                          errorText: id.birthPlaceUnknown
                              ? null
                              : err(
                                  AssistantIssue.birthPlace,
                                  l10n.asstMissingBirthPlace,
                                ),
                          onChanged: (_) => _texts(),
                        ),
                        AssistantUnknownBox(
                          label: l10n.asstBirthPlaceUnknown,
                          value: id.birthPlaceUnknown,
                          onChanged: _birthPlaceUnknown,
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
                      errorText: err(
                        AssistantIssue.nationality,
                        l10n.asstMissingNationality,
                      ),
                      onChanged: (v) => _cubit.updateIdentity(
                        _id.copyWith(nationality: () => v),
                      ),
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
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.asstRequiredLegend,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        );
      },
    );
  }
}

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
