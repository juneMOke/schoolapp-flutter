import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_cycle_palette.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le panneau d'un cycle : point de sa couleur, nom, « 2 niveaux · 8
/// articles », puis ses prix.
class PriceCyclePanel extends StatelessWidget {
  final SchoolLevelGroupBundle cycle;
  final int articles;
  final Widget child;

  const PriceCyclePanel({
    super.key,
    required this.cycle,
    required this.articles,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = cycleColorForCode(cycle.group.code);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: ResultsPanel.decoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  tone.withValues(alpha: AppDimensions.finFeesCycleHeadTint),
                  tone.withValues(alpha: 0),
                ],
                stops: const [0, AppDimensions.finFeesCycleHeadStop],
              ),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.gridGap,
            ),
            child: Wrap(
              spacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  width: AppDimensions.finFeesCycleDot,
                  height: AppDimensions.finFeesCycleDot,
                  decoration: BoxDecoration(
                    color: tone,
                    shape: BoxShape.circle,
                  ),
                ),
                Text(
                  cycle.group.name,
                  style: AppTypography.titleLarge.copyWith(
                    fontFamily: 'Lora',
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  l10n.boutiqueStockGridCycleMeta(
                    cycle.levels.length,
                    articles,
                  ),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}
