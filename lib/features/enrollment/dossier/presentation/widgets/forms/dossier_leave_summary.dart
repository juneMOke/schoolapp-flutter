import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'élève dont on quitte le dossier : initiales, nom, « matricule ·
/// classe ».
class DossierLeaveStudent {
  final String initials;
  final String name;
  final String detail;

  const DossierLeaveStudent({
    required this.initials,
    required this.name,
    required this.detail,
  });
}

/// La carte de la fenêtre de sortie : l'élève, « Non enregistré », et une
/// puce par section touchée (« identité »).
class DossierLeaveSummary extends StatelessWidget {
  final DossierLeaveStudent student;
  final List<DossierSection> touched;

  const DossierLeaveSummary({
    super.key,
    required this.student,
    required this.touched,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // L'élève à gauche, « Non enregistré » à droite (img14) ; la
          // pastille passe dessous quand la fenêtre est étroite.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: AppDimensions.asstPreviewAvatarCompact,
                    height: AppDimensions.asstPreviewAvatarCompact,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.warningInk,
                      borderRadius: AppRadius.brMd,
                    ),
                    child: Text(
                      student.initials,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.textOnDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppDimensions.asstLeaveSummaryTextMax,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          student.name,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          student.detail,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              _Pill(
                text: l10n.asstLeaveNotSavedPill,
                ink: AppColors.error,
                icon: Icons.error_outline_rounded,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final s in touched)
                _Pill(
                  text: s.word(l10n),
                  ink: AppColors.bleuArdoise,
                  icon: s.icon,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color ink;
  final IconData icon;

  const _Pill({required this.text, required this.ink, required this.icon});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: ink.withValues(alpha: PdDim.softPercent / 100),
      borderRadius: AppRadius.brPill,
      border: Border.all(color: ink.withValues(alpha: PdDim.linePercent / 100)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: PdDim.editGlyph, color: ink),
        const SizedBox(width: AppSpacing.xs),
        Text(
          text,
          style: AppTypography.labelMedium.copyWith(
            color: ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
