import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_identity_sections.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_field_grid.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// 3 · Scolarité : l'année précédente → la classe demandée, puis moyenne,
/// classement et année validée. « Modifier » ouvre l'année cible (étape 4),
/// « Modifier l'année précédente » l'étape 3 (V8).
class StudentFileSchoolingSection extends StatelessWidget {
  final EnrollmentDetail detail;
  final String? yearName;
  final String? targetClass;
  final StudentFileEditStep onEdit;

  const StudentFileSchoolingSection({
    super.key,
    required this.detail,
    required this.yearName,
    required this.targetClass,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final school = detail.enrollmentDetail;
    final missing = detail.dossierGaps.contains(DossierGap.previousYear);
    final narrow = studentFileIsNarrow(context);
    final title = l10n.studentFileSectionSchooling;
    final onEdit = this.onEdit;
    final previous = _previousBox(l10n, missing);
    final target = _Box(
      highlighted: true,
      eyebrow: yearName == null
          ? l10n.studentFileClassToDefine
          : l10n.studentFileTargetClass(yearName!),
      title: targetClass ?? l10n.studentFileClassToDefine,
    );
    final arrow = Icon(
      narrow ? Icons.arrow_downward_rounded : Icons.arrow_forward_rounded,
      size: AppDimensions.dossierEditIcon,
      color: AppColors.terreCuite,
    );
    final rate = school.previousRate;
    final validated = school.validatedPreviousYear;
    return StudentFileSection(
      number: 3,
      title: title,
      hasGap: missing,
      action: studentFileEditAction(
        l10n,
        section: title,
        step: EnrollmentWizardStep.targetAcademic,
        onEdit: onEdit,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (narrow)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                previous,
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Center(child: arrow),
                ),
                target,
              ],
            )
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: previous),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Center(child: arrow),
                  ),
                  Expanded(child: target),
                ],
              ),
            ),
          if (!missing) ...[
            const SizedBox(height: AppSpacing.md),
            StudentFileFieldGrid(
              fields: [
                StudentFileField(
                  l10n.studentFileAverage,
                  rate == null ? null : '${_rate(rate)} %',
                ),
                StudentFileField(
                  l10n.studentFileRank,
                  school.previousRank?.toString(),
                ),
                StudentFileField(l10n.yearValidated, switch (validated) {
                  true => l10n.summaryYes,
                  false => l10n.summaryNo,
                  null => null,
                }),
              ],
            ),
          ],
          if (onEdit != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: StudentFileEditButton(
                label: l10n.studentFileEditPreviousYear,
                onPressed: () => onEdit(EnrollmentWizardStep.previousAcademic),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _rate(double rate) =>
      rate == rate.roundToDouble() ? rate.toStringAsFixed(0) : '$rate';

  Widget _previousBox(AppLocalizations l10n, bool missing) {
    final school = detail.enrollmentDetail;
    final year = school.previousAcademicYear.trim();
    final eyebrow = year.isEmpty
        ? l10n.studentFilePreviousYearNoYear
        : l10n.studentFilePreviousYear(year);
    final onEdit = this.onEdit;
    if (missing) {
      return _Box(
        eyebrow: eyebrow,
        body: Align(
          alignment: Alignment.centerLeft,
          child: StudentFileToCompleteTag(
            onTap: onEdit == null
                ? null
                : () => onEdit(EnrollmentWizardStep.previousAcademic),
          ),
        ),
      );
    }
    final cls = [
      school.previousSchoolLevelGroup.trim(),
      school.previousSchoolLevel.trim(),
    ].where((p) => p.isNotEmpty).join(' · ');
    return _Box(
      eyebrow: eyebrow,
      title: cls.isEmpty ? '—' : cls,
      subtitle: school.previousSchoolName.trim().isEmpty
          ? null
          : school.previousSchoolName,
    );
  }
}

class _Box extends StatelessWidget {
  final String eyebrow;
  final String? title;
  final String? subtitle;
  final Widget? body;
  final bool highlighted;

  const _Box({
    required this.eyebrow,
    this.title,
    this.subtitle,
    this.body,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.dossierSchoolingBoxMinHeight,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.terreCuiteSoft : AppColors.surface,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: highlighted ? AppColors.warning : AppColors.border,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(eyebrow.toUpperCase(), style: studentFileLabelStyle()),
          const SizedBox(height: AppSpacing.xs),
          if (title != null)
            Text(
              title!,
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ?body,
        ],
      ),
    );
  }
}
