import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_block.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_type_visuals.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';

/// Une rubrique d'une famille ouverte : elle mène au Registre filtré.
class ExpenseFamilyTypeLine extends StatelessWidget {
  final ExpenseStatsTypeShare type;

  /// La rubrique de la tablette : son nom et son icône font foi.
  final ExpenseType? local;
  final String currency;
  final Color ink;
  final ValueChanged<String> onTap;

  const ExpenseFamilyTypeLine({
    super.key,
    required this.type,
    required this.local,
    required this.currency,
    required this.ink,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final local = this.local;
    final label = local?.label ?? type.label ?? '—';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Material(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brSm,
        child: InkWell(
          onTap: () => onTap(label),
          borderRadius: AppRadius.brSm,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  Icon(
                    local == null
                        ? ExpenseTypeVisuals.fallbackIcon
                        : ExpenseTypeVisuals.icon(local.icon),
                    size: AppDimensions.detailMiniIconSize,
                    color: ink,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.financeInk,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    ExpenseRegisterLabels.amount(type.tally.amount, currency),
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.financeInk,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: AppDimensions.detailMiniIconSize,
                    color: AppColors.textMuted,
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
