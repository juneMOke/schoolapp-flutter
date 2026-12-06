import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une étape (ou un examen) à saisir, avec la part des notes posées sur toute
/// la classe.
typedef CoteUnitChoice = ({String id, String label, double progress});

class CoteUnitsBar extends StatelessWidget {
  final List<CoteUnitChoice> units;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const CoteUnitsBar({
    super.key,
    required this.units,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.coteCourseUnitsLabel,
          style: AppTypography.labelCaps.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        for (final unit in units) _pill(l10n, unit),
      ],
    );
  }

  Widget _pill(AppLocalizations l10n, CoteUnitChoice unit) {
    final selected = unit.id == selectedId;
    final percent = (unit.progress * 100).round();
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.coteCourseUnitSemantics(unit.label, percent),
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.bleuProfond : AppColors.papier,
        borderRadius: AppRadius.brMd,
        child: InkWell(
          borderRadius: AppRadius.brMd,
          onTap: () => onSelected(unit.id),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppDimensions.coteCourseUnitMinWidth,
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.tight,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.coteCourseUnitProgress(unit.label, percent),
                    style: AppTypography.labelLarge.copyWith(
                      color: selected
                          ? AppColors.blancCasse
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  CoteProgressBar(
                    value: unit.progress,
                    color: selected ? AppColors.orDoux : AppColors.bleuArdoise,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Une barre de progression mince, de 0 à 1.
class CoteProgressBar extends StatelessWidget {
  final double value;
  final Color color;

  const CoteProgressBar({super.key, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.brSm,
    child: LinearProgressIndicator(
      value: value.clamp(0, 1),
      minHeight: AppDimensions.coteCourseProgress,
      color: color,
      backgroundColor: AppColors.border,
    ),
  );
}
