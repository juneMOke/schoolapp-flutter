import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une famille ou un article vendu : ce qui l'introduit, son nom, sa
/// quantité, et sa jauge dessous.
class ShopGaugeRow extends StatelessWidget {
  final Widget lead;
  final String label;

  /// « 60 % », avant la quantité.
  final String? hint;
  final int quantity;

  /// La part remplie, de 0 à 100.
  final double percent;
  final Color color;
  final VoidCallback onTap;

  const ShopGaugeRow({
    super.key,
    required this.lead,
    required this.label,
    this.hint,
    required this.quantity,
    required this.percent,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: [label, formatCount(quantity), ?hint].join(', '),
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brSm,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        child: Row(
          children: [
            lead,
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: AppTypography.finance.copyWith(
                            color: AppColors.financeInk,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (hint case final h?)
                        Text(
                          h,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textMutedAa,
                          ),
                        ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        formatCount(quantity),
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.financeInk,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  // La clé rejoue la jauge quand la période change.
                  ResultsGauge(
                    key: DashboardMotion.of(context).figuresMove
                        ? ValueKey(percent)
                        : null,
                    percent: percent,
                    color: color,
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
