import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les deux circuits (R8) : demander avant, ou déclarer après.
class ExpenseCircuitChoice extends StatelessWidget {
  final ExpenseMode mode;
  final ValueChanged<ExpenseMode> onChanged;

  const ExpenseCircuitChoice({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cards = [
      _Card(
        icon: Icons.how_to_reg_outlined,
        title: l10n.expenseModeAuthorization,
        hint: l10n.depFormAuthorize,
        selected: mode == ExpenseMode.authorization,
        onTap: () => onChanged(ExpenseMode.authorization),
      ),
      _Card(
        icon: Icons.receipt_long_outlined,
        title: l10n.expenseModeDeclaration,
        hint: l10n.depFormPaid,
        selected: mode == ExpenseMode.declaration,
        onTap: () => onChanged(ExpenseMode.declaration),
      ),
    ];
    return Semantics(
      container: true,
      label: l10n.expenseModeSemantics,
      child: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth <
                MediaQuery.textScalerOf(
                  context,
                ).scale(AppDimensions.depPaySourceStack)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: cards,
              )
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [for (final card in cards) Expanded(child: card)],
                ),
              ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  const _Card({
    required this.icon,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    inMutuallyExclusiveGroup: true,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brMd,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.modeSwitch,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gridGap,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.bleuArdoiseSoft
                : AppColors.surfaceRaised,
            borderRadius: AppRadius.brMd,
            border: Border.all(
              color: selected ? AppColors.bleuArdoise : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    size: AppDimensions.depRowActionIcon,
                    color: selected
                        ? AppColors.terreCuite
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      title,
                      style: AppTypography.depAction.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.bleuProfond,
                      ),
                    ),
                  ),
                  if (selected)
                    const Icon(
                      Icons.check_circle_outline,
                      size: AppDimensions.depRowActionIcon,
                      color: AppColors.bleuArdoise,
                    ),
                ],
              ),
              Text(
                hint,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
