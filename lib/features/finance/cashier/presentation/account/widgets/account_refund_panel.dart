import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Remboursement à faire » (U2) : un frais a baissé après paiement, et rien
/// d'ouvert n'a pu recevoir l'excédent. Le geste viendra plus tard (U7).
class AccountRefundPanel extends StatelessWidget {
  final MoneyBag refundsDue;

  const AccountRefundPanel({super.key, required this.refundsDue});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final amount = [
      for (final m in refundsDue.withoutZeros.entries)
        AccountText.money(m.amountInCents, m.currency),
    ].join(' · ');
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.feeStatusPartialSoft,
          borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.currency_exchange_outlined,
              color: AppColors.feeStatusPartial,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.finBillAccountRefundTitle(amount),
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.finBillAccountRefundBody,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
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
