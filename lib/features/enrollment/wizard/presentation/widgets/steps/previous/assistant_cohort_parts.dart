import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Un nouveau clic sur le choix retenu l'annule. » · « Effacer ce choix ».
class AssistantClearChoice extends StatelessWidget {
  final VoidCallback onClear;

  const AssistantClearChoice({super.key, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        Text(
          l10n.asstSchoolingToggleNote,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        TextButton.icon(
          onPressed: onClear,
          icon: const Icon(
            Icons.restart_alt_rounded,
            size: AppDimensions.asstStepGlyphCompact,
          ),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.bleuArdoise,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            textStyle: AppTypography.labelMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          label: Text(l10n.asstSchoolingClear),
        ),
      ],
    );
  }
}

/// Rattaché : le rappel de son dossier et de son année précédente.
class AssistantCohortAttached extends StatelessWidget {
  final AssistantState state;

  const AssistantCohortAttached({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final a = state.returning.attached!;
    final p = state.form.previousYear;
    final summary = [
      p.schoolName,
      p.levelName,
      p.academicYear,
      switch (p.validated) {
        true => l10n.asstPreviousPassedYes,
        false => l10n.asstPreviousPassedNo,
        null => null,
      },
    ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' · ');
    return AssistantCohortPanel(
      children: [
        Row(
          children: [
            const Icon(
              Icons.link_rounded,
              size: AppDimensions.asstStepGlyph,
              color: AppColors.vertSavane,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                l10n.asstCohortAttached,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          [a.displayName, ?a.shownMatricule].join(' · '),
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        if (summary.isNotEmpty)
          Text(
            summary,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          [
            l10n.asstCohortAttachedHint,
            if (a.filesDropped) l10n.asstAttachFilesDropped,
          ].join(' '),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Le cadre des blocs « Déjà chez nous » (recherche, rattaché).
class AssistantCohortPanel extends StatelessWidget {
  final List<Widget> children;

  const AssistantCohortPanel({super.key, required this.children});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surfaceAlt,
      borderRadius: AppRadius.brLg,
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

/// « Première scolarisation : aucune information à saisir. »
class AssistantFirstSchoolNote extends StatelessWidget {
  final String text;

  const AssistantFirstSchoolNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) => EteeloDashedContainer(
    backgroundColor: AppColors.asstStepPreviousYear.withValues(alpha: 0.05),
    borderColor: AppColors.asstStepPreviousYear.withValues(alpha: 0.4),
    borderRadius: AppRadius.brMd,
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Row(
      children: [
        const Icon(
          Icons.check_circle_outline_rounded,
          size: AppDimensions.asstStepGlyph,
          color: AppColors.asstStepPreviousYear,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.bleuArdoise,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

/// « Déjà chez nous » sans dossier retrouvé : ses renseignements à la main,
/// tous facultatifs.
class AssistantOursManualHeading extends StatelessWidget {
  const AssistantOursManualHeading({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.asstOursManualTitle,
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          l10n.asstOursManualHint,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
