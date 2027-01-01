import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les élèves à qui il manque des notes, et leurs cours sans note.
class ResultsFillStudents extends StatelessWidget {
  final List<ResultsStudentFill> students;

  const ResultsFillStudents({super.key, required this.students});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.rdNeutralCell),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, s) in students.indexed) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.rdRowLine,
              ),
            ResultsCascade(index: i, child: _row(l10n, s)),
          ],
        ],
      ),
    );
  }

  Widget _row(AppLocalizations l10n, ResultsStudentFill s) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.rdTilePad,
      vertical: AppDimensions.rdFriseGap,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PersonAvatar(
          firstName: s.student.prenom ?? s.student.postnom ?? '',
          lastName: s.student.nom,
          personId: s.student.studentId,
          size: AppDimensions.rdStudentAvatar,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      s.student.fullName,
                      style: AppTypography.resultsBannerControl.copyWith(
                        color: AppColors.bleuProfond,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    l10n.rdCourseCount(s.courses.length),
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.rdLateInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.tight,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final c in s.courses)
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.rdLateSoft,
                        borderRadius: AppRadius.brPill,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs / 2,
                        ),
                        child: Text(
                          c,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.rdLateInk,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// « Chaque élève a une note dans chaque cours. »
class ResultsFillNote extends StatelessWidget {
  final String text;

  const ResultsFillNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surfaceAlt,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.info_outline_rounded,
          size: AppSpacing.lg,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTypography.resultsBannerText.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}
