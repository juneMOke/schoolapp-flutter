import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/widgets/eteelo_date_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/gender.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/gender_segmented_field.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/nationality_dropdown_field.dart';
import 'package:school_app_flutter/features/student/domain/entities/student_detail.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/identity_photo_layout.dart';
import 'package:school_app_flutter/features/student_photo/presentation/widgets/photo_slot.dart';

class PersonalInfoStepBody extends StatelessWidget {
  final StudentDetail studentDetail;
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController surnameController;
  final TextEditingController birthPlaceController;

  /// Fiche santé de l'enfant. Le champ vit ici — c'est une donnée de l'élève,
  /// pas de sa scolarité — mais la colonne est portée par l'INSCRIPTION : côté
  /// serveur `saveStudent` est un get-or-return, et une note posée sur l'élève
  /// serait figée à vie dès la première saisie. L'étape écrivant déjà les deux
  /// tables, le formulaire n'a pas à s'en apercevoir.
  final TextEditingController medicalNotesController;
  final String selectedNationality;
  final List<String> nationalityOptions;
  final Gender selectedGender;
  final DateTime? selectedDate;
  final ValueChanged<String?> onNationalityChanged;
  final ValueChanged<Gender?> onGenderChanged;
  final ValueChanged<DateTime?> onDateChanged;
  final void Function(BuildContext) onSave;
  final String enrollmentId;
  final bool showInlineSaveButton;
  final bool canSave;
  final bool isEditable;
  final String? firstNameError;
  final String? lastNameError;
  final String? surnameError;
  final String? birthPlaceError;
  final String? nationalityError;
  final String? dateOfBirthError;

  const PersonalInfoStepBody({
    super.key,
    required this.studentDetail,
    required this.firstNameController,
    required this.lastNameController,
    required this.surnameController,
    required this.birthPlaceController,
    required this.medicalNotesController,
    required this.selectedNationality,
    required this.nationalityOptions,
    required this.selectedGender,
    required this.selectedDate,
    required this.onNationalityChanged,
    required this.onGenderChanged,
    required this.onDateChanged,
    required this.onSave,
    required this.enrollmentId,
    required this.showInlineSaveButton,
    required this.canSave,
    this.isEditable = true,
    this.firstNameError,
    this.lastNameError,
    this.surnameError,
    this.birthPlaceError,
    this.nationalityError,
    this.dateOfBirthError,
  });

  /// Le nom porté par la modale de capture : ce qui est saisi, sinon ce que
  /// le dossier connaît.
  String get _studentName {
    final typed = [
      lastNameController.text,
      surnameController.text,
      firstNameController.text,
    ].map((p) => p.trim()).where((p) => p.isNotEmpty).join(' ');
    if (typed.isNotEmpty) return typed;
    return [
      studentDetail.lastName,
      studentDetail.firstName,
    ].where((p) => p.trim().isNotEmpty).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(AppTheme.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IdentityPhotoLayout(
            // Un élève sans identifiant n'a pas encore de place où ranger sa
            // photo ; la photo se gère hors du dossier, même verrouillé.
            photo: studentDetail.id.isEmpty
                ? null
                : PhotoSlot(
                    studentId: studentDetail.id,
                    studentName: _studentName,
                  ),
            fields: WizardFieldsGrid(
              fields: [
                WizardGridField(
                  EteeloTextInput(
                    label: l10n.lastName,
                    capitalization: EteeloTextCapitalization.upper,
                    controller: lastNameController,
                    required: true,
                    errorText: lastNameError,
                    readOnly: !isEditable,
                  ),
                ),
                WizardGridField(
                  EteeloTextInput(
                    label: l10n.surname,
                    capitalization: EteeloTextCapitalization.upper,
                    controller: surnameController,
                    required: true,
                    errorText: surnameError,
                    readOnly: !isEditable,
                  ),
                ),
                // R33 : Nom · Post-nom · Prénom, y compris à la saisie. Le
                // prénom est facultatif (R2).
                WizardGridField(
                  EteeloTextInput(
                    label: l10n.studentFirstNameOptional,
                    capitalization: EteeloTextCapitalization.upper,
                    controller: firstNameController,
                    errorText: firstNameError,
                    readOnly: !isEditable,
                  ),
                ),
                WizardGridField(
                  EteeloDateInput(
                    label: l10n.dateOfBirth,
                    placeholder: l10n.dateHint,
                    value: selectedDate,
                    required: true,
                    errorText: dateOfBirthError,
                    enabled: isEditable,
                    readOnly: !isEditable,
                    lastDate: DateTime.now(),
                    initialPickerDate: DateTime(DateTime.now().year - 10),
                    locale: const Locale('fr'),
                    helpText: l10n.selectDateOfBirthHelpText,
                    cancelText: l10n.cancel,
                    confirmText: l10n.confirm,
                    onChanged: onDateChanged,
                  ),
                ),
                WizardGridField(
                  EteeloTextInput(
                    label: l10n.birthPlace,
                    controller: birthPlaceController,
                    required: true,
                    errorText: birthPlaceError,
                    readOnly: !isEditable,
                  ),
                ),
                WizardGridField(
                  NationalityDropdownField(
                    label: l10n.nationality,
                    value: selectedNationality,
                    options: nationalityOptions,
                    onChanged: onNationalityChanged,
                    requiredField: true,
                    errorText: nationalityError,
                    enabled: isEditable,
                    readOnly: !isEditable,
                  ),
                ),
                // Genre (contrôle segmenté M/F) — pleine largeur, comme
                // « Année validée » à l'étape 3.
                WizardGridField(
                  GenderSegmentedField(
                    width: double.infinity,
                    label: l10n.gender,
                    selectedGender: selectedGender,
                    requiredField: true,
                    helpMessage: l10n.genderHelp,
                    onChanged: onGenderChanged,
                    enabled: isEditable,
                    readOnly: !isEditable,
                  ),
                  fullWidth: true,
                ),
                // Fiche santé — pleine largeur, en fin de bloc : c'est le seul
                // champ libre de l'étape, et le seul qu'on relira un jour
                // d'urgence.
                WizardGridField(
                  EteeloTextInput(
                    label: l10n.medicalNotesLabel,
                    controller: medicalNotesController,
                    placeholder: l10n.medicalNotesHelp,
                    keyboardType: EteeloTextInputType.multiline,
                    minLines: 3,
                    maxLines: 5,
                    // Le contrat serveur rejette au-delà de 2000 : mieux vaut
                    // buter à la frappe que perdre la saisie sur un 422, qui
                    // n'arriverait qu'après la finalisation du dossier.
                    inputFormatters: [LengthLimitingTextInputFormatter(2000)],
                    readOnly: !isEditable,
                  ),
                  fullWidth: true,
                ),
              ],
            ),
          ),
          if (showInlineSaveButton) ...[
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerRight,
              child: SessionWriteGate(
                child: FilledButton.icon(
                  onPressed: !canSave ? null : () => onSave(context),
                  icon: const Icon(Icons.save_outlined),
                  label: Text(l10n.savePersonalInfo),
                  style: FilledButton.styleFrom(
                    backgroundColor: canSave ? const Color(0xFF0EA5E9) : null,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                    elevation: canSave ? 6 : 0,
                    shadowColor: const Color(
                      0xFF0EA5E9,
                    ).withValues(alpha: 0.45),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
