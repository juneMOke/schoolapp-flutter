import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_cash_forecast.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_payout_proof.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Espèces en caisse » (R11) : ce que le paiement demande par mode, et la
/// caisse d'espèces en face. Un avertissement, jamais un blocage (Q5).
class PaymentCashCard extends StatelessWidget {
  final PayrollCashForecast forecast;
  final Widget? action;

  const PaymentCashCard({super.key, required this.forecast, this.action});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String money(int cents) =>
        PayrollPaymentLabels.money(cents, forecast.currency);
    return ResultsPanel(
      icon: Icons.account_balance_wallet_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finFeesIconBlueSoft,
      title: l10n.payrollPaymentsCashTitle,
      subtitle: l10n.payrollPaymentsCashHint,
      action: action,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          _status(l10n, money),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: [
              for (final mode in PayoutMode.values)
                if ((forecast.needs[mode] ?? 0) > 0)
                  _need(l10n, mode, money(forecast.needs[mode]!)),
            ],
          ),
          if (forecast.availableInCents case final available?
              when forecast.cashInCents > 0)
            _gauge(l10n, available, money),
        ],
      ),
    );
  }

  Widget _status(AppLocalizations l10n, String Function(int) money) {
    final available = forecast.availableInCents;
    final (tone, icon, title, hint) = available == null
        ? (
            EtTone.neutral,
            Icons.info_outline,
            null,
            l10n.payrollPaymentsCashUnknown,
          )
        : forecast.isShort
        ? (
            EtTone.warn,
            Icons.warning_amber_rounded,
            l10n.payrollPaymentsCashShort(money(-forecast.afterInCents!)),
            l10n.payrollPaymentsCashShortHint,
          )
        : (
            EtTone.ok,
            Icons.check_circle_outline,
            l10n.payrollPaymentsCashCovers,
            l10n.payrollPaymentsCashNeeds(
              money(forecast.cashInCents),
              money(available),
            ),
          );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tone.soft,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: tone.strong.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: tone.strong),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(
                      color: tone.strong,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                Text(
                  hint,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _need(AppLocalizations l10n, PayoutMode mode, String amount) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        PayrollPayoutProof.iconOf(mode),
        size: AppDimensions.payKindIcon,
        color: AppColors.bleuArdoise,
      ),
      const SizedBox(width: AppSpacing.xs),
      Flexible(
        child: Text.rich(
          TextSpan(
            text: '${PayrollLabels.mode(l10n, mode)} ',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
            children: [
              TextSpan(
                text: amount,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _gauge(
    AppLocalizations l10n,
    int available,
    String Function(int) money,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: [
      ClipRRect(
        borderRadius: AppRadius.brPill,
        child: LinearProgressIndicator(
          minHeight: AppDimensions.payGauge,
          value: available <= 0
              ? 1
              : (forecast.cashInCents / available).clamp(0, 1),
          color: forecast.isShort ? AppColors.gestureWarn : AppColors.gestureOk,
          backgroundColor: AppColors.gestureNeutralSoft,
        ),
      ),
      Text(
        l10n.payrollPaymentsCashBalance(
          money(forecast.balanceInCents!),
          money(forecast.afterInCents!),
        ),
        style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
      ),
    ],
  );
}
