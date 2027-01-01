import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_level.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_source.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/duplicates/assistant_duplicate_compare.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/duplicates/assistant_duplicate_status_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête d'un élève retrouvé (D6) : initiales, « NOM POST-NOM Prénom »,
/// matricule, statut · classe, la force de la ressemblance ; « Voir le
/// détail » / « Masquer ».
class AssistantDuplicateCardHeader extends StatelessWidget {
  final EnrollmentDuplicateCandidate candidate;
  final bool open;
  final VoidCallback onToggle;

  const AssistantDuplicateCardHeader({
    super.key,
    required this.candidate,
    required this.open,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = candidate;
    final id = c.identity;
    final details = c.details;
    final status = switch (c) {
      _ when c.source == EnrollmentDuplicateSource.previousYearCohort =>
        l10n.asstDupStatusLastYear,
      _ when c.suspendedAt != null => l10n.asstDupStatusSuspended,
      _ when details?.isDraft ?? false => l10n.asstDupStatusDraft,
      _ => l10n.asstDupStatusEnrolled,
    };
    final level = details?.levelName;
    final match = switch (c.level) {
      EnrollmentDuplicateLevel.certain => l10n.asstDupMatchCertain,
      EnrollmentDuplicateLevel.probable => l10n.asstDupMatchProbable,
      EnrollmentDuplicateLevel.possible => l10n.asstDupMatchPossible,
    };
    final initials = [id.lastName, id.firstName]
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase())
        .join();
    final (Color statusInk, Color statusBg, IconData? statusIcon) = switch (c) {
      _ when c.source == EnrollmentDuplicateSource.previousYearCohort => (
        AppColors.bleuArdoise,
        AppColors.gestureInfoSoft,
        null,
      ),
      _ when c.suspendedAt != null => (
        AppColors.gestureNeutral,
        AppColors.gestureNeutralSoft,
        null,
      ),
      _ when details?.isDraft ?? false => (
        AppColors.gestureWarn,
        AppColors.gestureWarnSoft,
        Icons.edit_outlined,
      ),
      _ => (AppColors.gestureOk, AppColors.gestureOkSoft, Icons.check_rounded),
    };
    return InkWell(
      onTap: onToggle,
      borderRadius: AppRadius.brLg,
      child: Ink(
        decoration: BoxDecoration(
          color: open ? AppColors.gestureNeutralSoft : null,
          borderRadius: open
              ? const BorderRadius.vertical(top: AppRadius.lg)
              : AppRadius.brLg,
          border: open
              ? const Border(bottom: BorderSide(color: AppColors.border))
              : null,
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              radius: AppDimensions.asstSectionTile / 2,
              backgroundColor: AppColors.bleuArdoise,
              child: Text(
                initials,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.textOnDark,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: AssistantDuplicateCompare.nameOf(
                            id.lastName,
                            id.surname,
                            '',
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        if (id.firstName.trim().isNotEmpty)
                          TextSpan(text: ' ${id.firstName.trim()}'),
                      ],
                    ),
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.bleuProfond,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (details?.matriculationNumber case final m?)
                        Text(m, style: AssistantDuplicateCompare.matricule),
                      AssistantDuplicateStatusPill(
                        label: level == null ? status : '$status · $level',
                        ink: statusInk,
                        background: statusBg,
                        icon: statusIcon,
                      ),
                      Text(
                        match,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.warningInk,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: onToggle,
              iconAlignment: IconAlignment.end,
              icon: Icon(
                open
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
              ),
              label: Text(open ? l10n.asstDupHide : l10n.asstDupShow),
            ),
          ],
        ),
      ),
    );
  }
}
