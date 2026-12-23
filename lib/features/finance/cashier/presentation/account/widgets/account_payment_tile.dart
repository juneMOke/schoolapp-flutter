import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un reçu de la frise : l'heure, « Reçu FA-2026-0147 », qui a payé et qui
/// a encaissé, les frais réglés (soldé, acompte), le montant et l'œil.
class AccountPaymentTile extends StatelessWidget {
  final AccountPayment payment;
  final VoidCallback onOpen;

  const AccountPaymentTile({
    super.key,
    required this.payment,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cancelled = payment.cancelled;
    final who = [
      if (payment.payerName case final n?) l10n.finBillAccountPaidBy(n),
      if (payment.collectedByName case final n?)
        l10n.finBillAccountCollectedBy(n),
    ].join(' · ');
    final amount = [
      for (final m in payment.amounts.withoutZeros.entries)
        AccountText.money(m.amountInCents, m.currency),
    ].join(' · ');
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    final amountText = Text(
      amount,
      style: AppTypography.titleSmall.copyWith(
        color: cancelled ? AppColors.textMuted : AppColors.financePaidInk,
        fontWeight: FontWeight.w700,
        decoration: cancelled ? TextDecoration.lineThrough : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        // Étroit : le montant passe sous les frais réglés.
        final narrow = box.maxWidth < AppDimensions.finBillAccountTileInlineMin;
        return _tile(l10n, who, muted, amountText, narrow);
      },
    );
  }

  Widget _tile(
    AppLocalizations l10n,
    String who,
    TextStyle muted,
    Widget amountText,
    bool narrow,
  ) {
    final cancelled = payment.cancelled;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: AppDimensions.finBillAccountTimeBadge,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            decoration: const BoxDecoration(
              color: AppColors.bleuArdoiseSoft,
              borderRadius: AppRadius.brSm,
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.receipt_outlined,
                  size: AppDimensions.detailMiniIconSize,
                  color: AppColors.bleuArdoise,
                ),
                Text(
                  AccountText.time(SchoolTime.wallClock(payment.paidAt), l10n),
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.bleuArdoise,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.receiptNumber == null
                      ? l10n.finBillAccountReceiptPending
                      : l10n.finBillAccountReceipt(payment.receiptNumber!),
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (who.isNotEmpty) Text(who, style: muted),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    if (cancelled)
                      _chip(
                        l10n.finBillAccountCancelled,
                        AppColors.error,
                        AppColors.gestureDangerSoft,
                      ),
                    for (final a in payment.allocations)
                      switch (a.settled) {
                        true => _chip(
                          l10n.finBillAccountLineSettled(a.feeName),
                          AppColors.feeStatusPaid,
                          AppColors.feeStatusPaidSoft,
                        ),
                        false => _chip(
                          l10n.finBillAccountLinePartial(a.feeName),
                          AppColors.feeStatusPartial,
                          AppColors.feeStatusPartialSoft,
                        ),
                        null => _chip(
                          a.feeName,
                          AppColors.textSecondary,
                          AppColors.surfaceAlt,
                        ),
                      },
                  ],
                ),
                if (narrow) ...[
                  const SizedBox(height: AppSpacing.xs),
                  amountText,
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (!narrow) ...[amountText, const SizedBox(width: AppSpacing.sm)],
          IconButton.filledTonal(
            onPressed: onOpen,
            tooltip: l10n.finBillAccountOpenReceipt,
            icon: const Icon(Icons.visibility_outlined),
            style: IconButton.styleFrom(
              minimumSize: const Size.square(AppDimensions.minTouchTarget),
              backgroundColor: AppColors.bleuArdoiseSoft,
              foregroundColor: AppColors.bleuArdoise,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _chip(String text, Color ink, Color soft) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
    child: Text(
      text,
      style: AppTypography.labelSmall.copyWith(
        color: ink,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
