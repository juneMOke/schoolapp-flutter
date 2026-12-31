import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// En tête de Paiements : l'argent sorti que le serveur n'a pas enregistré.
/// Rien n'est effacé : on rattache, ou on retire avec un motif.
class PaymentsRegularizeBand extends StatelessWidget {
  final List<PayrollRefusedMoney> refused;
  final String Function(String staffMemberId) nameOf;

  /// `null` : le compte ne fait que lire.
  final ValueChanged<PayrollRefusedMoney>? onReattach;
  final ValueChanged<PayrollRefusedMoney>? onRemove;

  const PaymentsRegularizeBand({
    super.key,
    required this.refused,
    required this.nameOf,
    required this.onReattach,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = AppTypography.bodySmall.copyWith(color: AppColors.textPrimary);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.gestureDangerSoft,
          borderRadius: AppRadius.brLg,
          border: Border.all(color: AppColors.feeStatusDueBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.error,
                  size: AppSpacing.xl,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '${l10n.payrollPaymentsOrphanTitle} · ${refused.length}',
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            Text(l10n.payrollPaymentsOrphanHint, style: body),
            for (final money in refused) _row(context, l10n, money, body),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n,
    PayrollRefusedMoney money,
    TextStyle style,
  ) {
    final paid = money.disbursement;
    final month = PayrollPaymentLabels.month(context, paid.month);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.payrollPaymentsOrphanRow(
                nameOf(paid.staffMemberId),
                MoneyFormat.format(paid.amount),
                money.manual == null
                    ? month
                    : l10n.payrollPaymentsManualItem(month),
              ),
              style: style.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              PayrollPaymentLabels.code(l10n, paid.syncErrorCode),
              style: style.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        if (onReattach != null || onRemove != null)
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              if (onReattach case final reattach?)
                KubaButton(
                  label: l10n.payrollPaymentsReattach,
                  icon: Icons.link_rounded,
                  tone: KubaButtonTone.outline,
                  height: AppDimensions.minTouchTarget,
                  onPressed: () => reattach(money),
                ),
              if (onRemove case final remove?)
                KubaButton(
                  label: l10n.payrollPaymentsRemove,
                  tone: KubaButtonTone.outline,
                  height: AppDimensions.minTouchTarget,
                  onPressed: () => remove(money),
                ),
            ],
          ),
      ],
    );
  }
}
