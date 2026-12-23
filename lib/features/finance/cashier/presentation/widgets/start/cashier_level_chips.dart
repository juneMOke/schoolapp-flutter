import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_cycle_palette.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/cashier_search.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les classes d'un cycle en puces : point du cycle, nom, nombre d'élèves.
class CashierLevelChips extends StatelessWidget {
  final CashierCycle cycle;
  final ValueChanged<CashierLevel> onLevel;

  const CashierLevelChips({
    super.key,
    required this.cycle,
    required this.onLevel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = cycleColorForCode(
      cycle.code.isEmpty ? cycle.name : cycle.code,
    );
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final level in cycle.levels)
          Semantics(
            button: true,
            label: '${level.name}, ${l10n.finBillStudents(level.studentCount)}',
            excludeSemantics: true,
            child: EtHoverLift(
              lift: 1,
              borderRadius: AppRadius.brMd,
              builder: (context, _) => Material(
                color: AppColors.surfaceRaised,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.brMd,
                  side: BorderSide(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onLevel(level),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppDimensions.minTouchTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: AppSpacing.sm, color: tone),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            level.name,
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.bleuProfond,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            formatCount(level.studentCount),
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
