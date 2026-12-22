import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_sheet.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_payment_tile.dart';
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
}) => showEteeloAdaptiveSheet<AccountFeeChoice>(
  context: context,
  builder: (_) => AccountFeeSheet(
    fee: fee,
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

  const AccountFeeSheet({
    super.key,
    required this.fee,
    required this.payments,
    required this.canCollect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            fee.name,
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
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
            style: muted,
          ),
          const SizedBox(height: AppSpacing.md),
          Flexible(
            child: payments.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                    ),
                    child: Text(
                      l10n.finBillFeeSheetNone,
                      textAlign: TextAlign.center,
                      style: muted,
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: payments.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final p = payments[i];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AccountText.weekdayLong(
                              SchoolTime.wallClock(p.paidAt),
                              l10n,
                            ),
                            style: muted,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          AccountPaymentTile(
                            payment: p,
                            onOpen: () => Navigator.of(
                              context,
                            ).pop(AccountFeeOpenPayment(p)),
                          ),
                        ],
                      );
                    },
                  ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              EteeloButton.secondary(
                label: l10n.finBillFeeSheetClose,
                fullWidth: false,
                onPressed: () => Navigator.of(context).pop(),
              ),
              if (canCollect && !fee.settled)
                EteeloButton.primary(
                  label: l10n.finBillFeeSheetCollect,
                  icon: Icons.payments_outlined,
                  fullWidth: false,
                  onPressed: () =>
                      Navigator.of(context).pop(const AccountFeeCollect()),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
