import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_installment_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc D5 : un frais de l'élève. Nom, « Soldé », l'œil ; coût, payé, reste ;
/// la barre de progression ; puis chaque tranche (ou l'échéance unique).
class AccountFeeCard extends StatelessWidget {
  final AccountFee fee;
  final Color edge;
  final DateTime today;
  final VoidCallback onOpen;

  /// Carte étroite : les tranches empilent leur pastille.
  final bool compact;

  const AccountFeeCard({
    this.compact = false,
    super.key,
    required this.fee,
    required this.edge,
    required this.today,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final single = fee.installments.length < 2;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.brMd,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: edge,
                child: const SizedBox(width: AppDimensions.finBillAccountEdge),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _head(l10n),
                      const SizedBox(height: AppSpacing.sm),
                      _figures(l10n),
                      const SizedBox(height: AppSpacing.sm),
                      _progress(context, l10n),
                      const SizedBox(height: AppSpacing.xs),
                      for (var i = 0; i < fee.installments.length; i++)
                        AccountInstallmentRow(
                          installment: fee.installments[i],
                          label: single
                              ? l10n.finBillAccountSingleDue
                              : l10n.finBillAccountInstallment(
                                  fee.installments[i].rank ?? i + 1,
                                ),
                          today: today,
                          divider: i > 0,
                          stacked: compact,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _head(AppLocalizations l10n) => Row(
    children: [
      Expanded(
        child: Text(
          fee.name,
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.financeInk,
          ),
        ),
      ),
      if (fee.settled) ...[
        EtBump(
          trigger: fee.settled,
          playOnFirstBuild: true,
          child: const Icon(
            Icons.verified,
            color: AppColors.financePaidInk,
            size: AppDimensions.financeRowIconSize,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          l10n.finBillAccountFeeSettled,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.financePaidInk,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
      IconButton.filledTonal(
        onPressed: onOpen,
        tooltip: l10n.finBillAccountFeeOpen,
        icon: const Icon(Icons.visibility_outlined),
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppDimensions.minTouchTarget),
          backgroundColor: AppColors.bleuArdoiseSoft,
          foregroundColor: AppColors.bleuArdoise,
        ),
      ),
    ],
  );

  Widget _figures(AppLocalizations l10n) {
    Widget cell(String label, int cents, Color soft, Color ink) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brSm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                AccountText.money(cents, fee.currency),
                style: AppTypography.titleSmall.copyWith(
                  color: cents == 0 && ink != AppColors.financeInk
                      ? AppColors.textMuted
                      : ink,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final left = fee.remainingCents;
    return Row(
      children: [
        cell(
          l10n.finBillAccountFeeCost,
          fee.costCents,
          AppColors.surfaceAlt,
          AppColors.financeInk,
        ),
        const SizedBox(width: AppSpacing.sm),
        cell(
          l10n.finBillAccountFeePaid,
          fee.paidCents,
          AppColors.feeStatusPaidSoft,
          AppColors.feeStatusPaid,
        ),
        const SizedBox(width: AppSpacing.sm),
        cell(
          l10n.finBillAccountFeeLeft,
          left,
          left == 0 ? AppColors.surfaceAlt : AppColors.gestureDangerSoft,
          AppColors.error,
        ),
      ],
    );
  }

  Widget _progress(BuildContext context, AppLocalizations l10n) {
    final ink = fee.settled
        ? AppColors.feeStatusPaid
        : fee.percent == 0
        ? AppColors.error
        : AppColors.feeStatusPartial;
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: AppRadius.brSm,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: fee.percent / 100),
              duration: etDuration(context, AppMotion.trackFill),
              curve: AppMotion.outCurve,
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: AppDimensions.finBillAccountProgress,
                color: AppColors.feeStatusPaid,
                backgroundColor: fee.settled
                    ? AppColors.feeStatusPaidSoft
                    : AppColors.gestureDangerSoft,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          l10n.finBillAccountPercent(fee.percent),
          style: AppTypography.labelSmall.copyWith(
            color: ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
