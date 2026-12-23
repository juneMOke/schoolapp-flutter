import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';

/// « Classes » : un champ qui ouvre la liste des classes du cycle, chacune
/// cochable sans refermer la liste ; le nombre choisi dans le cycle en
/// pastille.
class FeeLevelPicker extends StatelessWidget {
  final String label;
  final String hint;
  final List<SchoolLevel> levels;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  const FeeLevelPicker({
    super.key,
    required this.label,
    required this.hint,
    required this.levels,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final inCycle = [
      for (final l in levels)
        if (selected.contains(l.id)) l,
    ];
    final text = inCycle.isEmpty ? hint : inCycle.map((l) => l.name).join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: AppTypography.labelFormLarge.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.tight),
        MenuAnchor(
          menuChildren: [
            for (final l in levels)
              CheckboxMenuButton(
                value: selected.contains(l.id),
                closeOnActivate: false,
                onChanged: (_) => onToggle(l.id),
                child: Text(l.name),
              ),
          ],
          builder: (context, controller, _) => Semantics(
            button: true,
            label: label,
            value: text,
            excludeSemantics: true,
            child: InkWell(
              borderRadius: AppRadius.brMd,
              onTap: () =>
                  controller.isOpen ? controller.close() : controller.open(),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.minTouchTarget,
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  borderRadius: AppRadius.brMd,
                  border: Border.all(color: AppColors.borderStrong),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMedium.copyWith(
                          color: inCycle.isEmpty
                              ? AppColors.textMuted
                              : AppColors.financeInk,
                        ),
                      ),
                    ),
                    if (inCycle.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(left: AppSpacing.sm),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.bleuArdoise,
                          borderRadius: AppRadius.brPill,
                        ),
                        child: Text(
                          '${inCycle.length}',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.kubaBannerOn,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
