import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_parts.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_photo_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// H · Bandeau de la feuille (§4.6) : l'en-tête de la Fiche d'inscription,
/// le nom de l'élève à la place du titre, la photo d'identité à droite.
class StudentFileHeader extends StatelessWidget {
  final String studentId;
  final String fullName;
  final String initials;
  final String? yearName;
  final String? targetClass;

  const StudentFileHeader({
    super.key,
    required this.studentId,
    required this.fullName,
    required this.initials,
    required this.yearName,
    required this.targetClass,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = studentFileIsNarrow(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.bleuProfond, AppColors.bleuArdoise],
        ),
      ),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          const KubaPatternLayer(),
          Padding(
            padding: EdgeInsets.all(narrow ? AppSpacing.lg : AppSpacing.xl),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: _identity(l10n, narrow)),
                const SizedBox(width: AppSpacing.lg),
                StudentFilePhotoFrame(
                  studentId: studentId,
                  studentName: fullName,
                  initials: initials,
                  compact: narrow,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _identity(AppLocalizations l10n, bool narrow) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.splashBrandPrimary,
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.textOnDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          l10n.splashBrandSecondary,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.orDoux,
            letterSpacing: AppDimensions.dossierTitleLetterSpacing * 2,
          ),
        ),
        SizedBox(height: narrow ? AppSpacing.lg : AppSpacing.xxl),
        Text(
          l10n
              .studentFileEyebrow(yearName ?? l10n.studentFileCurrentYear)
              .toUpperCase(),
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.orDoux,
            fontWeight: FontWeight.w700,
            letterSpacing: AppDimensions.dossierTitleLetterSpacing,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          fullName,
          style:
              (narrow ? AppTypography.titleLarge : AppTypography.headlineMedium)
                  .copyWith(
                    color: AppColors.textOnDark,
                    fontWeight: FontWeight.w700,
                  ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          targetClass ?? l10n.studentFileClassToDefine,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textOnDark.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }
}
