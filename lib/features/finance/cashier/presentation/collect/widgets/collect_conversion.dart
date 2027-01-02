import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_amount_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un frais payé dans l'autre devise (R6, maquette 17) : la valeur à
/// régler et ce que le parent donne, l'un recalculé de l'autre au taux du
/// jour, puis la ligne de conversion.
///
/// Frais en $ payé en FC : les deux se tapent (A, A bis). Frais en FC payé
/// en $ : on tape la valeur, les dollars se déduisent (dollar entier
/// supérieur, rendu en francs — B).
class CollectConversion extends StatelessWidget {
  final CollectLine line;
  final CollectOutcome? outcome;
  final int rateMicros;
  final bool stacked;
  final void Function(int? cents, CollectDriver driver) onTyped;

  const CollectConversion({
    super.key,
    required this.line,
    required this.outcome,
    required this.rateMicros,
    required this.stacked,
    required this.onTyped,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final usdFee = line.feeCurrency == CurrencyCode.usd;
    final value = CollectAmountField(
      label: usdFee ? l10n.finCollectValueUsd : l10n.finCollectValueCdf,
      currency: line.feeCurrency,
      cents: outcome?.allocationCents ?? 0,
      fill: AppColors.finCollectFieldTint,
      allLabel: l10n.finCollectAllShort,
      allSelected: outcome?.settles ?? false,
      onAll: () => onTyped(null, CollectDriver.value),
      onChanged: (c) => onTyped(c, CollectDriver.value),
    );
    final given = CollectAmountField(
      label: usdFee ? l10n.finCollectGivesCdf : l10n.finCollectGivesUsd,
      currency: line.payIn,
      cents: outcome?.receivedCents ?? 0,
      ink: CollectLook.ink(line.payIn),
      onChanged: (c) => onTyped(c, CollectDriver.given),
    );
    const swap = Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Icon(
        Icons.repeat,
        color: AppColors.terreCuite,
        size: AppDimensions.finCollectSwapIcon,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stacked) ...[
          value,
          const SizedBox(height: AppSpacing.sm),
          given,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: value),
              const Padding(
                padding: EdgeInsets.only(
                  bottom: AppSpacing.sm + AppSpacing.xs / 2,
                ),
                child: swap,
              ),
              Expanded(child: given),
            ],
          ),
        if (_formula(l10n) case final f?) ...[
          const SizedBox(height: AppSpacing.md),
          // M9 : la ligne de conversion descend sous les champs.
          EtRiseIn(
            offset: const Offset(0, -AppSpacing.xs),
            duration: AppMotion.entrance,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm + AppSpacing.xs / 2,
                vertical: AppSpacing.xs + AppSpacing.xs / 2,
              ),
              decoration: const BoxDecoration(
                color: AppColors.bleuArdoiseSoft,
                borderRadius: AppRadius.brSm,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.repeat,
                    size: AppDimensions.detailMiniIconSize,
                    color: AppColors.bleuArdoise,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      f,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.bleuArdoise,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// « 80 $ × 2 850 = 228 000 FC » ; en B, le rendu.
  String? _formula(AppLocalizations l10n) {
    final o = outcome;
    if (o == null) return null;
    final rate = MoneyFormat.amountOnly(
      Money(rateMicros ~/ 10000, CurrencyCode.cdf),
    );
    String fmt(int c, String cur) => MoneyFormat.compact(Money(c, cur));
    if (line.feeCurrency == CurrencyCode.usd) {
      return l10n.finCollectFormula(
        fmt(o.allocationCents, CurrencyCode.usd),
        rate,
        fmt(o.receivedCents, CurrencyCode.cdf),
      );
    }
    return l10n.finCollectFormulaChange(
      fmt(o.allocationCents, CurrencyCode.cdf),
      rate,
      fmt(o.receivedCents, CurrencyCode.usd),
      fmt(o.changeCdfCents, CurrencyCode.cdf),
    );
  }
}
