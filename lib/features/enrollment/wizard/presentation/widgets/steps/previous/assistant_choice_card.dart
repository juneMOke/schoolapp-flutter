import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/labels/form_field_label.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_segment_track.dart';

/// Une grande carte de choix (« Il était dans une autre école » / « C'est sa
/// première école ») : icône, titre, précision ; liseré et coche quand choisie.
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
                ? AppColors.asstStepPreviousYear.withValues(alpha: 0.10)
                : AppColors.surfaceRaised,
            borderRadius: AppRadius.brLg,
            border: Border.all(
              color: selected
                  ? AppColors.asstStepPreviousYear
                  : AppColors.border,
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
                      ? AppColors.asstStepPreviousYear
                      : AppColors.asstStepIdleFill,
                  borderRadius: AppRadius.brMd,
                ),
                child: Icon(
                  // Choisie : la coche prend la place du dessin.
                  selected ? Icons.check_rounded : icon,
                  size: AppDimensions.asstStepGlyph,
                  color: selected
                      ? AppColors.textOnDark
                      : AppColors.asstStepPreviousYear,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.bleuProfond,
                        fontWeight: FontWeight.w600,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormFieldLabel(
          matchesInputLabel: true,
          label: label,
          requiredField: false,
          helpMessage: '',
        ),
        const SizedBox(height: AppSpacing.tight),
        AssistantSegmentTrack<bool>(
          options: [
            AssistantSegment(
              value: true,
              label: yes,
              icon: Icons.check_rounded,
            ),
            AssistantSegment(
              value: false,
              label: no,
              icon: Icons.close_rounded,
            ),
          ],
          value: value,
          tone: AppColors.vertSavane,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
