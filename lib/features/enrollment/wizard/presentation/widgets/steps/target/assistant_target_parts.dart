import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_bold_text.dart';

/// Une remarque sur la classe : proposition de l'an dernier, ou classe figée.
class AssistantTargetNote extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;

  /// Les mots mis en gras (les deux classes de la proposition).
  final List<String> strong;

  const AssistantTargetNote({
    super.key,
    required this.icon,
    required this.text,
    this.action,
    this.strong = const [],
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      color: AppColors.orDoux.withValues(alpha: 0.14),
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.orDoux.withValues(alpha: 0.5)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: AppDimensions.asstStepGlyph,
          color: AppColors.asstStepTarget,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Text.rich(
                assistantBoldParts(text, strong),
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              ?action,
            ],
          ),
        ),
      ],
    ),
  );
}

/// La classe retenue et son barème.
class AssistantTargetRecap extends StatelessWidget {
  final String title;
  final String subtitle;

  const AssistantTargetRecap({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.bleuArdoise.withValues(alpha: 0.08),
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.bleuArdoise.withValues(alpha: 0.3)),
    ),
    child: Row(
      children: [
        Container(
          width: AppDimensions.asstStepDot,
          height: AppDimensions.asstStepDot,
          decoration: const BoxDecoration(
            color: AppColors.bleuArdoise,
            borderRadius: AppRadius.brMd,
          ),
          child: const Icon(
            Icons.school_outlined,
            size: AppDimensions.asstStepGlyph,
            color: AppColors.textOnDark,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.bleuProfond,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
