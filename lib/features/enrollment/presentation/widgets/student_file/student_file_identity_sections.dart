import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_utils.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_facts.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_field_grid.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre l'assistant à une étape ; `null` sans le droit de modifier (Q1).
typedef StudentFileEditStep = ValueChanged<EnrollmentWizardStep>?;

/// Le bouton « Modifier » d'une section, ou rien sans le droit.
Widget? studentFileEditAction(
  AppLocalizations l10n, {
  required String section,
  required EnrollmentWizardStep step,
  required StudentFileEditStep onEdit,
  String? label,
  IconData icon = Icons.edit_outlined,
}) {
  if (onEdit == null) return null;
  final text = label ?? l10n.studentFileEdit;
  return StudentFileEditButton(
    label: text,
    icon: icon,
    semanticLabel: label == null ? l10n.studentFileEditSection(section) : text,
    onPressed: () => onEdit(step),
  );
}

/// 1 · Identité de l'élève.
class StudentFileIdentitySection extends StatelessWidget {
  final EnrollmentDetail detail;
  final StudentFileEditStep onEdit;

  const StudentFileIdentitySection({
    super.key,
    required this.detail,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final student = detail.studentDetail;
    final missingFirstName = detail.dossierGaps.contains(DossierGap.firstName);
    final title = l10n.studentFileSectionIdentity;
    String? orDash(String value) => value.trim().isEmpty ? null : value;
    return StudentFileSection(
      number: 1,
      title: title,
      hasGap: missingFirstName,
      action: studentFileEditAction(
        l10n,
        section: title,
        step: EnrollmentWizardStep.personalInfo,
        onEdit: onEdit,
      ),
      child: StudentFileFieldGrid(
        fields: [
          StudentFileField(l10n.lastName, orDash(student.lastName)),
          StudentFileField(l10n.surname, orDash(student.surname)),
          missingFirstName
              ? StudentFileField.widget(
                  l10n.firstName,
                  StudentFileToCompleteTag(
                    onTap: onEdit == null
                        ? null
                        : () => onEdit!(EnrollmentWizardStep.personalInfo),
                  ),
                )
              : StudentFileField(l10n.firstName, orDash(student.firstName)),
          StudentFileField(
            l10n.dateOfBirth,
            StudentFileFacts.birthDate(student.dateOfBirth, l10n),
          ),
          StudentFileField(l10n.birthPlace, orDash(student.birthPlace)),
          StudentFileField(
            l10n.gender,
            EnrollmentSummaryUtils.genderLabel(student.gender.name, l10n),
          ),
          StudentFileField(l10n.nationality, orDash(student.nationality)),
        ],
      ),
    );
  }
}

/// 2 · Adresse.
class StudentFileAddressSection extends StatelessWidget {
  final EnrollmentDetail detail;
  final StudentFileEditStep onEdit;

  const StudentFileAddressSection({
    super.key,
    required this.detail,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final student = detail.studentDetail;
    final missing = detail.dossierGaps.contains(DossierGap.address);
    final title = l10n.studentFileSectionAddress;
    String? orNull(String value) => value.trim().isEmpty ? null : value;
    String? place(String value, String unknown) =>
        AddressUnknown.matches(value) ? unknown : orNull(value);
    return StudentFileSection(
      number: 2,
      title: title,
      hasGap: missing,
      action: studentFileEditAction(
        l10n,
        section: title,
        step: EnrollmentWizardStep.address,
        onEdit: onEdit,
      ),
      child: missing
          ? Align(
              alignment: Alignment.centerLeft,
              child: StudentFileToCompleteTag(
                onTap: onEdit == null
                    ? null
                    : () => onEdit!(EnrollmentWizardStep.address),
              ),
            )
          : StudentFileFieldGrid(
              fields: [
                StudentFileField(
                  l10n.city,
                  place(student.city, l10n.addressUnknownFeminine),
                ),
                StudentFileField(
                  l10n.district,
                  place(student.district, l10n.addressUnknownMasculine),
                ),
                StudentFileField(
                  l10n.municipality,
                  place(student.municipality, l10n.addressUnknownFeminine),
                ),
                StudentFileField(
                  l10n.neighborhood,
                  orNull(student.neighborhood),
                ),
                if (student.address.trim().isNotEmpty)
                  StudentFileField(
                    l10n.studentFileAddressComplement,
                    student.address,
                  ),
              ],
            ),
    );
  }
}
