import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le matricule à chasse fixe, sur le fond sombre de la carte.
class DossierMatriculeChip extends StatelessWidget {
  final String text;

  const DossierMatriculeChip({super.key, required this.text});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: AppColors.stateHoverOnDark,
      borderRadius: AppRadius.brSm,
      border: Border.all(color: AppColors.stateFocusOnDark),
    ),
    child: Text(
      text,
      style: AppTextStyles.identifier.copyWith(color: AppColors.textOnDark),
    ),
  );
}

/// Le statut (R1) : « Inscrit · dossier complet » vert, « Inscrit — à
/// compléter » ocre, « Désactivé » gris.
class DossierStatusPill extends StatelessWidget {
  final DossierStatus status;

  const DossierStatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: status.fill,
      borderRadius: AppRadius.brPill,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(status.icon, size: PdDim.landmarkIcon, color: status.ink),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            status.label(AppLocalizations.of(context)!),
            style: AppTypography.labelMedium.copyWith(
              color: status.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Les puces sous le nom : classe (couleur du cycle), « Nouvel élève » /
/// « Ancien élève », « Année 2026-2027 ».
class DossierCardChips extends StatelessWidget {
  final DossierFacts facts;

  const DossierCardChips({super.key, required this.facts});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final level = [?facts.levelName, ?facts.cycleName].join(' · ');
    final year = facts.yearName;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (level.isNotEmpty) _Chip(text: level, tone: facts.cycleTone),
        _Chip(
          text: facts.view.detail.enrollment.formerStudent
              ? l10n.pdFormerStudent
              : l10n.pdNewStudent,
        ),
        if (year != null) _Chip(text: l10n.pdYear(year)),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;

  /// La classe : fond et point de la couleur du cycle.
  final Color? tone;

  const _Chip({required this.text, this.tone});

  @override
  Widget build(BuildContext context) {
    final tone = this.tone;
    return Container(
      constraints: const BoxConstraints(minHeight: PdDim.chipHeight),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: tone == null
            ? AppColors.stateHoverOnDark
            : tone.withValues(alpha: 0.35),
        borderRadius: AppRadius.brPill,
        border: Border.all(
          color: tone == null
              ? AppColors.stateFocusOnDark
              : tone.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tone != null) ...[
            Container(
              width: PdDim.chipDot,
              height: PdDim.chipDot,
              decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              text,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.textOnDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
