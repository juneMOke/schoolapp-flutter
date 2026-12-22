import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_leave_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La pastille de l'en-tête : l'état du brouillon d'un coup d'œil.
class AssistantLeaveBadge extends StatelessWidget {
  final IconData icon;
  final Color ink;

  /// L'icône tourne pendant l'enregistrement (M11).
  final bool spinning;

  const AssistantLeaveBadge({
    super.key,
    required this.icon,
    required this.ink,
    this.spinning = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimensions.minTouchTarget,
    height: AppDimensions.minTouchTarget,
    // v2.2 (captures des fenêtres) : pastille pleine, encre blanche.
    decoration: BoxDecoration(color: ink, borderRadius: AppRadius.brMd),
    child: spinning ? AssistantSpin(child: _glyph()) : _glyph(),
  );

  Widget _glyph() => Icon(
    icon,
    size: AppDimensions.asstStepGlyph,
    color: AppColors.textOnDark,
  );
}

/// La carte du dossier quitté : initiales, nom, où l'on s'est arrêté, et la
/// pastille d'enregistrement.
class AssistantLeaveSummaryCard extends StatelessWidget {
  final AssistantLeaveSummary summary;
  final String pill;
  final Color ink;

  /// Sous la ligne du dossier : « Sera perdu : identité » (sortie sans
  /// brouillon).
  final List<String> lost;

  const AssistantLeaveSummaryCard({
    super.key,
    required this.summary,
    required this.pill,
    required this.ink,
    this.lost = const [],
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: AppDimensions.asstPreviewAvatarCompact,
                height: AppDimensions.asstPreviewAvatarCompact,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.bleuProfond,
                  borderRadius: AppRadius.brMd,
                ),
                child: Text(
                  summary.initials,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textOnDark,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      summary.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      summary.detail,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AssistantLeavePill(label: pill, ink: ink),
            ],
          ),
          if (lost.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.asstLeaveLostWill,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                for (final part in lost)
                  AssistantLeavePill(
                    label: part,
                    ink: AppColors.error,
                    filled: false,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Pastille d'état de la carte (« Enregistré à 17h59 », « Brouillon »).
class AssistantLeavePill extends StatelessWidget {
  final String label;
  final Color ink;

  /// Fond teinté (état) ; sinon fond de surface bordé (« identité »).
  final bool filled;

  const AssistantLeavePill({
    super.key,
    required this.label,
    required this.ink,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: filled ? ink.withValues(alpha: 0.10) : AppColors.surfaceRaised,
      borderRadius: AppRadius.brPill,
      border: Border.all(color: ink.withValues(alpha: 0.35)),
    ),
    child: Text(
      label,
      style: AppTypography.labelMedium.copyWith(
        color: ink,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Une ligne d'information avec sa petite icône teintée.
class AssistantLeaveLine extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final Widget child;

  const AssistantLeaveLine({
    super.key,
    required this.icon,
    required this.tint,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: tint.withValues(alpha: 0.10),
            borderRadius: AppRadius.brSm,
          ),
          child: Icon(
            icon,
            size: AppDimensions.asstStepGlyphCompact,
            color: tint,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: child),
      ],
    ),
  );
}
