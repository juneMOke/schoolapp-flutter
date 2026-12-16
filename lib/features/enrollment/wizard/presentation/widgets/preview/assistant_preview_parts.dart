import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_value_flash.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_preview.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_preview_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Vignette de l'élève : initiales, ou l'icône tant qu'aucun nom n'est saisi.
class AssistantPreviewAvatar extends StatelessWidget {
  final String initials;
  final double size;

  const AssistantPreviewAvatar({
    super.key,
    required this.initials,
    this.size = AppDimensions.asstPreviewAvatar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.textOnDark.withValues(alpha: 0.08),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.textOnDark.withValues(alpha: 0.7)),
      ),
      child: initials.isEmpty
          ? Icon(
              Icons.person_outline_rounded,
              color: AppColors.textOnDark,
              size: size / 3,
            )
          : Text(
              initials,
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.textOnDark,
              ),
            ),
    );
  }
}

/// La pastille sous le nom : la classe choisie, ou « classe à choisir »
/// (pointillés simulés par un liseré discret).
class AssistantPreviewLevelChip extends StatelessWidget {
  final String? levelName;

  const AssistantPreviewLevelChip({super.key, required this.levelName});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        borderRadius: AppRadius.brPill,
        border: Border.all(color: AppColors.textOnDark.withValues(alpha: 0.4)),
      ),
      child: Text(
        levelName ?? l10n.asstPreviewClassToChoose,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelSmall.copyWith(
          color: AppColors.textOnDark.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

/// Les quatre cases : matricule, frais de l'année, tuteur, né(e) le.
class AssistantPreviewTiles extends StatelessWidget {
  final AssistantPreviewTexts texts;

  const AssistantPreviewTiles({super.key, required this.texts});

  @override
  Widget build(BuildContext context) {
    final l10n = texts.l10n;
    Widget tile(
      IconData icon,
      String label,
      String value, {
      bool flash = false,
    }) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: AppDimensions.asstStepGlyphCompact - 2,
                  color: AppColors.orDoux,
                ),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textOnDark.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs / 2),
            AssistantValueFlash(
              value: flash ? value : '',
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textOnDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.textOnDark.withValues(alpha: 0.06),
        borderRadius: AppRadius.brMd,
      ),
      child: Column(
        children: [
          Row(
            children: [
              tile(
                Icons.qr_code_2_rounded,
                l10n.asstPreviewMatricule,
                // R5 : un élève rattaché garde son matricule.
                texts.state.returning.attached?.matricule ??
                    l10n.asstPreviewMatriculeLater,
              ),
              tile(
                Icons.payments_outlined,
                l10n.asstPreviewYearFees,
                texts.yearFees,
                flash: true,
              ),
            ],
          ),
          Row(
            children: [
              tile(
                Icons.call_outlined,
                l10n.asstPreviewGuardian,
                texts.guardian,
              ),
              tile(Icons.event_outlined, l10n.asstPreviewBorn, texts.born),
            ],
          ),
        ],
      ),
    );
  }
}

/// La synthèse (R14) : rouge tant qu'il reste des obligatoires, ocre pour
/// « à compléter », verte quand le dossier est complet.
class AssistantPreviewVerdict extends StatelessWidget {
  final AssistantPreviewTexts texts;

  const AssistantPreviewVerdict({super.key, required this.texts});

  @override
  Widget build(BuildContext context) {
    final ink = switch (texts.preview.verdict) {
      PreviewVerdict.remaining => AppColors.asstVerdictRemaining,
      PreviewVerdict.confirmable => AppColors.orDoux,
      PreviewVerdict.ready => AppColors.asstSavedOnDark,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.textOnDark.withValues(alpha: 0.08),
        borderRadius: AppRadius.brMd,
      ),
      child: Semantics(
        liveRegion: true,
        child: Text(
          texts.verdict,
          style: AppTypography.bodySmall.copyWith(color: ink),
        ),
      ),
    );
  }
}
