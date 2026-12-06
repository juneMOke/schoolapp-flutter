import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_stats.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/stats/palmares_kpi_cards.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La répartition des classés par tranche de 20 %, en petit.
class PalmaresMiniDistribution extends StatelessWidget {
  final PalmaresStats stats;

  const PalmaresMiniDistribution({super.key, required this.stats});

  /// Sous 40 % la terre cuite, sous 60 % l'or, au-delà le bleu.
  static const _weakBelow = 40;
  static const _fairBelow = 60;

  static Color _tone(int low) => low < _weakBelow
      ? AppColors.terreCuite
      : low < _fairBelow
      ? AppColors.orDoux
      : AppColors.bleuArdoise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    const width = PalmaresStats.binWidth;
    final top = stats.bins.fold<int>(1, (a, b) => a > b ? a : b);
    final height = AppDimensions.palmaresMiniChart * scale;
    // La place du chiffre au-dessus de la barre la plus haute.
    final barMax = height - AppSpacing.xl * scale;
    final small = AppTypography.labelSmall.copyWith(
      color: AppColors.textSecondary,
    );
    return PalmaresKpiFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.palmaresDistributionTitle,
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            height: height,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.borderStrong)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, count) in stats.bins.indexed) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '$count',
                          style: small.copyWith(
                            color: AppColors.bleuProfond,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Container(
                          height: count == 0
                              ? AppDimensions.palmaresMiniBarFloor
                              : (count / top * barMax).clamp(
                                  AppDimensions.palmaresMiniBarFloor,
                                  barMax,
                                ),
                          decoration: BoxDecoration(
                            color: _tone(i * width),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(AppSpacing.xs),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              for (final (i, _) in stats.bins.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.palmaresDistributionBin(i * width, (i + 1) * width),
                      style: small,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
