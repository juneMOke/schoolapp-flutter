import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne d'échéance d'une carte de frais : rang, date longue, « échu »,
/// part du frais, montant. Échue : fond rosé. Étroite (Q6) : la date sur sa
/// propre ligne, part et montant dessous. La toucher retrouve l'échéance dans
/// l'échéancier (M3) ; la cible déborde du dessin pour faire 48.
class FeeInstallmentLine extends StatelessWidget {
  final int rank;
  final String day;
  final bool due;
  final int percent;
  final String amount;
  final VoidCallback? onTap;

  const FeeInstallmentLine({
    super.key,
    required this.rank,
    required this.day,
    required this.due,
    required this.percent,
    required this.amount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final badge = Container(
      width: AppDimensions.finFeesRankBadge,
      height: AppDimensions.finFeesRankBadge,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: due ? AppColors.finFeesDueSoft : AppColors.bleuArdoiseSoft,
        borderRadius: AppRadius.brSm,
      ),
      child: Text(
        '$rank',
        textScaler: TextScaler.noScaling,
        style: FinFeesType.pill.copyWith(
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
              style: FinFeesType.pill.copyWith(color: AppColors.finFeesDueInk),
            ),
          ],
        ],
      ),
      style: FinFeesType.body,
    );
    final share = Text(l10n.finFeesPercent(percent), style: FinFeesType.note);
    final money = Text(
      amount,
      textAlign: TextAlign.end,
      style: FinFeesType.amount,
    );
    return EtPressable(
      onTap: onTap,
      borderRadius: AppRadius.brMd,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.finFeesRowGap,
        ),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.finFeesInstallmentMinHeight,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.finFeesMarkerGap,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: due ? AppColors.finFeesDueRow : AppColors.finFeesRow,
            borderRadius: AppRadius.brMd,
          ),
          child: LayoutBuilder(
            builder: (context, c) => Row(
              children: [
                badge,
                const SizedBox(width: AppDimensions.finFeesMarkerGap),
                if (c.maxWidth < AppDimensions.finFeesInstallmentStackMax)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        date,
                        // Part et montant se replient l'un sous l'autre
                        // plutôt que de déborder (texte ×1,3).
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: AppSpacing.sm,
                          children: [share, money],
                        ),
                      ],
                    ),
                  )
                else ...[
                  Expanded(child: date),
                  const SizedBox(width: AppSpacing.md),
                  share,
                  const SizedBox(width: AppSpacing.md),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: AppDimensions.finFeesAmountColumn,
                    ),
                    child: money,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
