import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne d'échéance d'une carte de frais : rang, date longue, « échu »,
/// part du frais, montant. Échue : fond rosé. Étroite (Q6) : la date sur sa
/// propre ligne, part et montant dessous.
class FeeInstallmentLine extends StatelessWidget {
  final int rank;
  final String day;
  final bool due;
  final int percent;
  final String amount;

  const FeeInstallmentLine({
    super.key,
    required this.rank,
    required this.day,
    required this.due,
    required this.percent,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final badge = Container(
      width: AppDimensions.finFeesRankBadge,
      height: AppDimensions.finFeesRankBadge,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: due ? AppColors.finFeesDueSoft : AppColors.surfaceRaised,
        borderRadius: AppRadius.brSm,
      ),
      child: Text(
        '$rank',
        style: AppTypography.labelMedium.copyWith(
          color: due ? AppColors.finFeesDueInk : AppColors.bleuArdoise,
        ),
      ),
    );
    final date = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: day),
          if (due) ...[
            const TextSpan(text: '  '),
            TextSpan(
              text: l10n.finFeesDuePill,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.finFeesDueInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
      style: AppTypography.bodyMedium.copyWith(color: AppColors.financeBodyInk),
    );
    final share = Text(
      l10n.finFeesPercent(percent),
      style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
    );
    final money = Text(
      amount,
      style: AppTypography.labelLarge.copyWith(
        color: AppColors.financeInk,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.finFeesInstallmentMinHeight,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: due ? AppColors.finFeesDueRow : AppColors.finFeesRow,
        borderRadius: AppRadius.brMd,
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          if (c.maxWidth < AppDimensions.finFeesInstallmentStackMax) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                badge,
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      date,
                      const SizedBox(height: AppSpacing.xs),
                      // Part et montant se replient l'un sous l'autre
                      // plutôt que de déborder (texte ×1,3).
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: AppSpacing.sm,
                        children: [share, money],
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
          return Row(
            children: [
              badge,
              const SizedBox(width: AppSpacing.md),
              Expanded(child: date),
              const SizedBox(width: AppSpacing.md),
              SizedBox(
                width: AppDimensions.finFeesPercentColumn,
                child: Align(alignment: Alignment.centerRight, child: share),
              ),
              const SizedBox(width: AppSpacing.lg),
              money,
            ],
          );
        },
      ),
    );
  }
}
