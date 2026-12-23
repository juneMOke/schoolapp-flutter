import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_payment_tile.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_buttons.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la caissière choisit dans le volet d'un frais.
sealed class AccountFeeChoice {
  const AccountFeeChoice();
}

/// L'œil d'un versement : sa fiche de reçu.
final class AccountFeeOpenPayment extends AccountFeeChoice {
  final AccountPayment payment;
  const AccountFeeOpenPayment(this.payment);
}

/// « Encaisser ce frais » (I4) : l'encaissement, ce frais coché.
final class AccountFeeCollect extends AccountFeeChoice {
  const AccountFeeCollect();
}

/// I7 : l'œil d'un frais ouvre ses versements, du plus récent au plus ancien.
Future<AccountFeeChoice?> showAccountFeeSheet(
  BuildContext context, {
  required AccountFee fee,
  required List<AccountPayment> payments,
  required bool canCollect,
  required Color Function(String? feeKey) feeColor,
}) => showCollectPopin<AccountFeeChoice>(
  context,
  AccountFeeSheet(
    fee: fee,
    feeColor: feeColor,
    payments: [
      for (final p in payments)
        if (p.allocations.any((a) => a.feeKey == fee.key)) p,
    ]..sort((a, b) => b.paidAt.compareTo(a.paidAt)),
    canCollect: canCollect,
  ),
);

class AccountFeeSheet extends StatelessWidget {
  final AccountFee fee;
  final List<AccountPayment> payments;
  final bool canCollect;
  final Color Function(String? feeKey) feeColor;

  const AccountFeeSheet({
    super.key,
    required this.fee,
    required this.payments,
    required this.canCollect,
    required this.feeColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return CollectPopin(
      overtitle: l10n.finBillAccountFees,
      title: fee.name,
      width: AppDimensions.finBillPopinWidth,
      head: [
        const SizedBox(height: AppSpacing.xs),
        Text(
          [
            '${l10n.finBillAccountFeeCost} '
                '${AccountText.money(fee.costCents, fee.currency)}',
            '${l10n.finBillAccountFeePaid} '
                '${AccountText.money(fee.paidCents, fee.currency)}',
            fee.settled
                ? l10n.finBillAccountFeeSettled
                : '${l10n.finBillAccountFeeLeft} '
                      '${AccountText.money(fee.remainingCents, fee.currency)}',
          ].join(' · '),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.kubaBannerOnMuted,
          ),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (payments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                l10n.finBillFeeSheetNone,
                textAlign: TextAlign.center,
                style: muted,
              ),
            ),
          for (final (i, p) in payments.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            Text(
              AccountText.weekdayLong(SchoolTime.wallClock(p.paidAt), l10n),
              style: muted,
            ),
            const SizedBox(height: AppSpacing.xs),
            AccountPaymentTile(
              payment: p,
              feeColor: feeColor,
              onOpen: () => Navigator.of(context).pop(AccountFeeOpenPayment(p)),
            ),
          ],
        ],
      ),
      actions: [
        CollectButton(
          label: l10n.finBillFeeSheetClose,
          tone: CollectButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
        if (canCollect && !fee.settled)
          CollectButton(
            label: l10n.finBillFeeSheetCollect,
            icon: Icons.payments_outlined,
            onPressed: () =>
                Navigator.of(context).pop(const AccountFeeCollect()),
          ),
      ],
    );
  }
}
