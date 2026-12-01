import 'package:school_app_flutter/features/student/domain/entities/student_detail.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_to_complete_line.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_detail.dart'
    as enrollment;
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_field.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_field_grid.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_section_card.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_step_constants.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_utils.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class SummaryAddressSection extends StatelessWidget {
  final enrollment.EnrollmentDetail enrollmentDetail;
  final ValueChanged<int> onEditRequested;

  const SummaryAddressSection({
    super.key,
    required this.enrollmentDetail,
    required this.onEditRequested,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final student = enrollmentDetail.studentDetail;

    return SummarySectionCard(
      title: l10n.address,
      icon: Icons.location_on_outlined,
      onEdit: () => onEditRequested(EnrollmentSummarySteps.address),
      child: _isBlank(student)
          ? SummaryToCompleteLine(l10n.summaryToCompleteNotProvided)
          : SummaryFieldGrid(
              items: [
                SummaryField(
                  label: l10n.city,
                  value: AddressUnknown.matches(student.city)
                      ? l10n.addressUnknownFeminine
                      : EnrollmentSummaryUtils.fallbackValue(
                          l10n,
                          student.city,
                        ),
                ),
                SummaryField(
                  label: l10n.district,
                  value: AddressUnknown.matches(student.district)
                      ? l10n.addressUnknownMasculine
                      : EnrollmentSummaryUtils.fallbackValue(
                          l10n,
                          student.district,
                        ),
                ),
                SummaryField(
                  label: l10n.municipality,
                  value: AddressUnknown.matches(student.municipality)
                      ? l10n.addressUnknownFeminine
                      : EnrollmentSummaryUtils.fallbackValue(
                          l10n,
                          student.municipality,
                        ),
                ),
                SummaryField(
                  label: l10n.fullAddress,
                  value: EnrollmentSummaryUtils.fallbackValue(
                    l10n,
                    student.address,
                  ),
                ),
              ],
            ),
    );
  }

  /// Étape facultative restée vide (R2) : une ligne « À compléter ».
  static bool _isBlank(StudentDetail student) => [
    student.city,
    student.district,
    student.municipality,
    student.neighborhood,
    student.address,
  ].every((value) => value.trim().isEmpty);
}
