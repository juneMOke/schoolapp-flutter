import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_leave_dialog.dart';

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
    decoration: BoxDecoration(
      color: ink.withValues(alpha: 0.30),
      borderRadius: AppRadius.brMd,
      border: Border.all(color: ink.withValues(alpha: 0.55)),
    ),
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

  const AssistantLeaveSummaryCard({
    super.key,
    required this.summary,
    required this.pill,
    required this.ink,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surfaceAlt,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.border),
    ),
    child: Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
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
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.asstLeaveSummaryTextMax,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                summary.name,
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
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: ink.withValues(alpha: 0.10),
            borderRadius: AppRadius.brPill,
            border: Border.all(color: ink.withValues(alpha: 0.35)),
          ),
          child: Text(
            pill,
            style: AppTypography.labelMedium.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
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
