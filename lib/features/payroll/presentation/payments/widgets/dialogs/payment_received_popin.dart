import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_overview.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'un agent a reçu (R7) : les trois totaux, puis chaque paiement.
/// Toucher un paiement rend son identifiant.
class PaymentReceivedPopin extends StatelessWidget {
  final PayrollReceivedByAgent row;
  final String name;

  /// `null` : toutes périodes.
  final String? month;

  const PaymentReceivedPopin({
    super.key,
    required this.row,
    required this.name,
    required this.month,
  });

  static Future<String?> show(
    BuildContext context,
    PaymentReceivedPopin popin,
  ) => showKubaPopin<String>(context, popin);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final month = this.month;
    return KubaPopin(
      overtitle: month == null
          ? l10n.payrollPaymentsReceivedAll
          : l10n.payrollPaymentsReceivedMonth(
              PayrollPaymentLabels.month(context, month),
            ),
      title: name,
      width: AppDimensions.payReasonWidth,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                _total(
                  l10n.payrollPaymentsKindSalaries,
                  row.salariesInCents,
                  AppColors.gestureOk,
                  AppColors.gestureOkSoft,
                ),
                _total(
                  l10n.payrollPaymentsKindArrears,
                  row.arrearsInCents,
                  AppColors.error,
                  AppColors.gestureDangerSoft,
                ),
                _total(
                  l10n.payrollPaymentsColTotal,
                  row.totalInCents,
                  AppColors.financeInk,
                  AppColors.gestureNeutralSoft,
                ),
              ],
            ),
          ),
          Material(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brLg,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (entry, cents) in row.payments)
                  _payment(context, l10n, entry, cents),
              ],
            ),
          ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.payrollPaymentsClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _total(String label, int cents, Color ink, Color soft) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelSmall.copyWith(color: ink)),
          Text(
            PayrollPaymentLabels.money(cents, row.currency),
            style: AppTypography.labelLarge.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _payment(
    BuildContext context,
    AppLocalizations l10n,
    PayrollPaymentEntry entry,
    int cents,
  ) => ListTile(
    onTap: () => Navigator.of(context).pop(entry.id),
    title: Text(
      PayrollPaymentLabels.title(context, entry),
      style: AppTypography.labelLarge.copyWith(
        color: AppColors.financeInk,
        fontWeight: FontWeight.w600,
      ),
    ),
    subtitle: Text(
      '${PayrollPaymentLabels.reference(l10n, entry)} · '
      '${PayrollPaymentLabels.day(context, entry.day)}',
      style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          PayrollPaymentLabels.money(cents, entry.currency),
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: AppColors.textMutedAa),
      ],
    ),
  );
}
