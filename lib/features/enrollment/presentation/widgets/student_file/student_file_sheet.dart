import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_attachments_section.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_facts.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_fees_section.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_gaps_callout.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_guardians_section.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_header.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_identity_sections.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_info_band.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_parts.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_schooling_section.dart';

/// La feuille du dossier (V2) : bandeau, bande d'informations, encadré des
/// manques, puis les six sections dans l'ordre de la Fiche d'inscription.
/// 880 de large au plus, centrée par la page.
class StudentFileSheet extends StatelessWidget {
  final EnrollmentDetail detail;
  final AcademicYearContext? yearContext;
  final DateTime today;

  /// Date de désactivation, `null` pour un élève actif (V5, V7).
  final DateTime? suspendedOn;
  final MoneyBag arrears;

  /// Voir [StudentFileInfoBand.pendingSync].
  final bool pendingSync;

  /// Ouvre l'assistant à une étape ; `null` sans le droit de modifier.
  final StudentFileEditStep onEdit;

  const StudentFileSheet({
    super.key,
    required this.detail,
    required this.yearContext,
    required this.today,
    required this.arrears,
    required this.onEdit,
    this.suspendedOn,
    this.pendingSync = false,
  });

  @override
  Widget build(BuildContext context) {
    final student = detail.studentDetail;
    final gaps = detail.dossierGaps;
    final yearName = StudentFileFacts.yearName(detail, yearContext);
    final targetClass = StudentFileFacts.targetClass(detail, yearContext);
    final previousYear = detail.enrollmentDetail.previousAcademicYear.trim();
    final narrow = studentFileIsNarrow(context);
    final onEdit = this.onEdit;
    final guardian = StudentFileFacts.primaryGuardian(detail.parentDetails);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brCard,
        boxShadow: AppElevation.shadowCard,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StudentFileHeader(
            studentId: student.id,
            fullName: StudentFileFacts.fullName(student),
            initials: StudentFileFacts.initials(student),
            yearName: yearName,
            targetClass: targetClass,
          ),
          StudentFileInfoBand(
            status: StudentFileFacts.status(
              gaps: gaps,
              suspended: suspendedOn != null,
            ),
            suspendedOn: suspendedOn,
            former: detail.enrollmentDetail.formerStudent,
            age: StudentFileFacts.ageOn(student.dateOfBirth, today),
            guardianPhone: guardian?.allPhones.first,
            onAddGuardian: onEdit == null
                ? null
                : () => onEdit(EnrollmentWizardStep.guardian),
            arrears: arrears,
            previousYear: previousYear.isEmpty ? null : previousYear,
            pendingSync: pendingSync,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              narrow ? AppSpacing.lg : AppSpacing.xl,
              AppSpacing.lg,
              narrow ? AppSpacing.lg : AppSpacing.xl,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (gaps.isNotEmpty)
                  StudentFileGapsCallout(
                    gaps: gaps,
                    onComplete: onEdit == null
                        ? null
                        : (gap) => onEdit(StudentFileFacts.stepForGap(gap)),
                  ),
                StudentFileIdentitySection(detail: detail, onEdit: onEdit),
                StudentFileAddressSection(detail: detail, onEdit: onEdit),
                StudentFileSchoolingSection(
                  detail: detail,
                  yearName: yearName,
                  targetClass: targetClass,
                  onEdit: onEdit,
                ),
                StudentFileGuardiansSection(
                  parents: detail.parentDetails,
                  gaps: gaps,
                  onEdit: onEdit,
                ),
                StudentFileAttachmentsSection(
                  studentId: student.id,
                  onEdit: onEdit,
                ),
                StudentFileFeesSection(
                  arrears: arrears,
                  previousYear: previousYear.isEmpty ? null : previousYear,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// La feuille centrée à 880 au plus, comme la Fiche.
class StudentFileSheetFrame extends StatelessWidget {
  final Widget child;

  const StudentFileSheetFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    // Hauteur du contenu : dans le pied, la feuille ne doit pas s'étirer.
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppDimensions.dossierSheetMaxWidth,
      ),
      child: child,
    ),
  );
}
