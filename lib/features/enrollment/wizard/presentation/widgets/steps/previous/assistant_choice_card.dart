import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une grande carte de choix (« Il était dans une autre école » / « C'est sa
/// première école ») : icône, titre, précision ; liseré bleu quand choisie.
class AssistantChoiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  const AssistantChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Semantics(
      button: true,
      selected: selected,
      label: '$title, $hint',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brLg,
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : AppMotion.fast,
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.bleuArdoise.withValues(alpha: 0.06)
                : AppColors.surfaceRaised,
            borderRadius: AppRadius.brLg,
            border: Border.all(
              color: selected ? AppColors.bleuArdoise : AppColors.border,
              width: selected
                  ? AppDimensions.asstChoiceBorderOn
                  : AppDimensions.asstChoiceBorderOff,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: AppDimensions.asstStepDot,
                height: AppDimensions.asstStepDot,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.bleuArdoise
                      : AppColors.asstStepIdleFill,
                  borderRadius: AppRadius.brMd,
                ),
                child: Icon(
                  icon,
                  size: AppDimensions.asstStepGlyph,
                  color: selected
                      ? AppColors.textOnDark
                      : AppColors.bleuArdoise,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      hint,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Deux options exclusives côte à côte (réussie / redouble), la choisie
/// pleine.
class AssistantTwoWayChoice extends StatelessWidget {
  final String label;
  final String yes;
  final String no;
  final bool? value;
  final ValueChanged<bool> onChanged;

  const AssistantTwoWayChoice({
    super.key,
    required this.label,
    required this.yes,
    required this.no,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    Widget option(bool v, String text, IconData icon) {
      final on = value == v;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          child: InkWell(
            onTap: () => onChanged(v),
            borderRadius: AppRadius.brMd,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: AppDimensions.minTouchTarget,
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? AppColors.vertSavane : Colors.transparent,
                borderRadius: AppRadius.brMd,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: AppDimensions.asstStepGlyphCompact,
                    color: on ? AppColors.textOnDark : AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      text,
                      style: AppTypography.labelMedium.copyWith(
                        color: on
                            ? AppColors.textOnDark
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelLarge.copyWith(
            fontFamily: 'Lora',
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.tight),
        Container(
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: const BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: AppRadius.brMd,
          ),
          child: Row(
            children: [
              option(true, yes, Icons.check_rounded),
              option(false, no, Icons.close_rounded),
            ],
          ),
        ),
      ],
    );
  }
}
