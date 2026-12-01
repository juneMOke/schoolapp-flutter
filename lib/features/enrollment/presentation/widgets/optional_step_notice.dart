import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Encadré « Étape facultative » en tête des étapes Adresse, Année
/// précédente, Tuteurs (et Pièces jointes) : il dit ce que l'absence coûte,
/// puis que le dossier sera « Inscrit — à compléter » (spec Inscriptions v1,
/// bloc « Encadré Étape facultative »).
class OptionalStepNotice extends StatelessWidget {
  final String consequence;

  const OptionalStepNotice({super.key, required this.consequence});

  /// L'encadré de [step], ou `null` pour une étape obligatoire.
  static Widget? forStep(EnrollmentWizardStep step, AppLocalizations l10n) {
    final consequence = switch (step) {
      EnrollmentWizardStep.address => l10n.optionalStepAddress,
      EnrollmentWizardStep.previousAcademic => l10n.optionalStepPreviousYear,
      EnrollmentWizardStep.guardian => l10n.optionalStepGuardians,
      EnrollmentWizardStep.attachments => l10n.optionalStepAttachments,
      _ => null,
    };
    return consequence == null
        ? null
        : OptionalStepNotice(consequence: consequence);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            size: 18,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: style,
                children: [
                  TextSpan(
                    text: l10n.optionalStepLead,
                    style: style.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(text: ' $consequence ${l10n.optionalStepTail}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
