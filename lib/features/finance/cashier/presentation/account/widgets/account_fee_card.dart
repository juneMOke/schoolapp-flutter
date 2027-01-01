import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_flash.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_installment_row.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/finance_eye_button.dart';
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

  /// Les tranches qui viennent d'être réglées s'éclairent (M10).
  final AccountFlash? flash;

  const AccountFeeCard({
    this.flash,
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
    return EtHoverLift(
      lift: AppDimensions.finBillCardLift,
      borderRadius: AppRadius.brMd,
      builder: (context, hovered) => Material(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        clipBehavior: Clip.antiAlias,
        // Toute la carte ouvre les versements du frais, comme l'œil.
        child: InkWell(
          onTap: onOpen,
          hoverColor: Colors.transparent,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg + AppSpacing.xs / 2,
                  AppSpacing.sm + AppSpacing.xs,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _head(l10n, hovered),
                    const SizedBox(height: AppSpacing.sm),
                    _figures(l10n),
                    const SizedBox(height: AppSpacing.sm),
                    _progress(context, l10n),
                    const SizedBox(height: AppSpacing.xs / 2),
                    for (var i = 0; i < fee.installments.length; i++)
                      AccountInstallmentRow(
                        installment: fee.installments[i],
                        label: single
                            ? l10n.finBillAccountSingleDue
                            : l10n.finBillAccountInstallment(
                                fee.installments[i].rank ?? i + 1,
                              ),
                        today: today,
                        first: i == 0,
                        stacked: compact,
                        flash: flash?.ofCharge(fee.installments[i].chargeId),
                        flashTrigger: flash,
                      ),
                  ],
                ),
              ),
              // La bande du frais, sur toute la hauteur de la carte.
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                child: ColoredBox(
                  color: edge,
                  child: const SizedBox(
                    width: AppDimensions.finBillAccountEdge,
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.brMd,
                      border: Border.all(
                        color: hovered
                            ? AppColors.finBillEyeBorder
                            : AppColors.finBillCardBorder,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _head(AppLocalizations l10n, bool hovered) => Row(
    children: [
      Expanded(
        child: Text(
          fee.name,
          style: AppTypography.finance.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      if (fee.settled) ...[
        EtBump(
          trigger: fee.settled,
          playOnFirstBuild: true,
          from: AppDimensions.finBillSealFrom,
          peak: AppDimensions.finBillSealPeak,
          duration: AppMotion.cascade,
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
      FinanceEyeButton(
        tooltip: l10n.finBillAccountFeeOpen,
        onPressed: onOpen,
        hovered: hovered,
      ),
    ],
  );

  Widget _figures(AppLocalizations l10n) {
    Widget cell(String label, int cents, Color soft, Color ink) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + AppSpacing.xs / 2,
          vertical: AppSpacing.tight,
        ),
        decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brSm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                AccountText.money(cents, fee.currency),
                style: AppTypography.titleSmall.copyWith(
                  color: cents == 0 && ink == AppColors.error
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
          AppColors.finBillCostWash,
          AppColors.financeInk,
        ),
        const SizedBox(width: AppSpacing.sm),
        cell(
          l10n.finBillAccountFeePaid,
          fee.paidCents,
          AppColors.finBillPaidWash,
          AppColors.financePaidInk,
        ),
        const SizedBox(width: AppSpacing.sm),
        cell(
          l10n.finBillAccountFeeLeft,
          left,
          left == 0 ? AppColors.finBillCostWash : AppColors.finBillLeftWash,
          AppColors.error,
        ),
      ],
    );
  }

  Widget _progress(BuildContext context, AppLocalizations l10n) {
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
                color: AppColors.finBillBar,
                backgroundColor: AppColors.finBillBarTrack,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        // « 100 % » et « 0 % » finissent au même endroit : les barres aussi.
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: AppSpacing.xl),
          child: Text(
            l10n.finBillAccountPercent(fee.percent),
            textAlign: TextAlign.end,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.financePaidInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
