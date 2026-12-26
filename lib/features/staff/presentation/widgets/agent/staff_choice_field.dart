import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_error_spot.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_field_label.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un choix exclusif entre deux ou trois valeurs courtes, en boutons côte à
/// côte : le sexe, le mode de rémunération, la devise.
class StaffChoiceField<T> extends StatelessWidget {
  final String label;
  final bool required;
  final Map<T, String> options;
  final T? value;
  final String? errorText;
  final ValueChanged<T> onChanged;

  const StaffChoiceField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) => StaffErrorSpot(
    wrong: errorText != null,
    child: Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(child: StaffFieldLabel(label, required: required)),
          const SizedBox(height: AppSpacing.tight),
          Row(
            children: [
              for (final (index, option) in options.entries.indexed) ...[
                if (index > 0) const SizedBox(width: AppSpacing.sm),
                Expanded(child: _option(option.key, option.value)),
              ],
            ],
          ),
          if (errorText case final error?) StaffFieldErrorText(error),
        ],
      ),
    ),
  );

  Widget _option(T option, String text) {
    final selected = option == value;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: EteeloActivatable(
        semanticLabel: text,
        onActivate: () => onChanged(option),
        builder: (context, highlight) => ExcludeSemantics(
          child: AnimatedContainer(
            duration: etDuration(context, AppMotion.fast),
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColors.bleuArdoiseSoft : AppColors.surface,
              borderRadius: AppRadius.brMd,
              border: Border.all(
                color: selected || highlight.focused
                    ? AppColors.bleuArdoise
                    : errorText != null
                    ? AppColors.error
                    : highlight.hovered
                    ? AppColors.borderStrong
                    : AppColors.border,
                width: selected || highlight.focused ? 1.5 : 1,
              ),
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: AppTypography.labelMedium.copyWith(
                color: selected
                    ? AppColors.bleuArdoise
                    : AppColors.textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Le refus d'un choix, sous lui : l'icône dit l'erreur sans la couleur.
class StaffFieldErrorText extends StatelessWidget {
  final String message;

  const StaffFieldErrorText(this.message, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.error_outline, size: 14, color: AppColors.error),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            message,
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
}
