import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_payout_proof.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les versements d'un agent : mode, date, preuve, montant. Le dernier
/// s'annule, pour qui verse.
class PaymentPayoutList extends StatelessWidget {
  final List<PayrollDisbursement> payouts;

  /// `null` : on lit seulement.
  final ValueChanged<PayrollDisbursement>? onCancel;

  const PaymentPayoutList({super.key, required this.payouts, this.onCancel});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (payouts.isEmpty) {
      return Text(
        l10n.payrollPaymentsAgentNoPayout,
        style: AppTypography.bodyMedium.copyWith(color: AppColors.textMutedAa),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        for (final paid in payouts) _row(context, l10n, paid),
        if (onCancel case final cancel?)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => cancel(payouts.last),
              icon: const Icon(Icons.undo_rounded),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              label: Text(l10n.payrollPaymentsAgentCancelPayout),
            ),
          ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n,
    PayrollDisbursement paid,
  ) => Row(
    children: [
      Icon(PayrollPayoutProof.iconOf(paid.mode), color: AppColors.gestureOk),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              PayrollLabels.mode(l10n, paid.mode),
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              [
                PayrollPaymentLabels.day(context, paid.paidAt),
                if ((paid.reference ?? '').isNotEmpty) paid.reference!,
                if (paid.signedRegister) l10n.payrollPaymentsAgentSigned,
                if (paid.afterClosing) l10n.payrollPaymentsAgentAfterClosing,
                if (paid.syncState == RecordSyncState.pending)
                  l10n.payrollPaymentsAgentPending,
              ].join(' · '),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      Text(
        MoneyFormat.format(paid.amount),
        style: AppTypography.labelLarge.copyWith(
          color: AppColors.financeInk,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
