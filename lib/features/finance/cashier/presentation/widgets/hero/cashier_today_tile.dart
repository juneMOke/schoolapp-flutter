import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Encaissé aujourd'hui · 61 reçus » et « 4 226 $ · 8 675 000 FC » (D1) :
/// ce que CE guichet a reçu en espèces depuis minuit, par devise, jamais
/// additionnées. Rien encore : « 0 $ · 0 FC ».
class CashierTodayTile extends StatelessWidget {
  final int receipts;
  final MoneyBag amounts;

  const CashierTodayTile({
    super.key,
    required this.receipts,
    required this.amounts,
  });

  static const _currencies = [CurrencyCode.usd, CurrencyCode.cdf];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = [
      for (final currency in _currencies)
        MoneyFormat.compact(amounts.amountIn(currency) ?? Money(0, currency)),
    ].join(' · ');
    return Semantics(
      container: true,
      label: '${l10n.finBillToday(receipts)}, $line',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.kubaBannerTile,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.kubaBannerOnFaint),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.account_balance_wallet_outlined,
              color: AppColors.orDoux,
              size: AppDimensions.kubaBannerActionIcon,
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.finBillToday(receipts),
                    style: AppTypography.labelSmall.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.kubaBannerOnMuted,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      line,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.kubaBannerOn,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
