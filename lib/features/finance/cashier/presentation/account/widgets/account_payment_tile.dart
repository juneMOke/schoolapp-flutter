import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/finance_eye_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un reçu de la frise : l'heure, « Reçu FA-2026-0147 », qui a payé et qui
/// a encaissé, les frais réglés (soldé, acompte), le montant et l'œil.
class AccountPaymentTile extends StatelessWidget {
  final AccountPayment payment;
  final VoidCallback onOpen;
  final Color Function(String? feeKey) feeColor;
  final Color? flash;
  final Object? flashTrigger;

  const AccountPaymentTile({
    super.key,
    required this.payment,
    required this.onOpen,
    required this.feeColor,
    this.flash,
    this.flashTrigger,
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
      fontWeight: FontWeight.w400,
      color: AppColors.textMuted,
    );
    final amountText = Text(
      amount,
      style: AppTypography.titleSmall.copyWith(
        fontSize: AppDimensions.finBillReceiptAmount,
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
    return EtHoverLift(
      lift: AppDimensions.finBillCardLift,
      borderRadius: AppRadius.brMd,
      builder: (context, hovered) => ClipRRect(
        borderRadius: AppRadius.brMd,
        child: EteeloRowFlash(
          color: flash,
          trigger: flashTrigger,
          // Toute la carte ouvre le reçu, comme l'œil : au survol elle se
          // teinte et l'œil se remplit (M9 du tableau de bord).
          child: AnimatedContainer(
            duration: etDuration(context, AppMotion.medium),
            curve: AppMotion.outCurve,
            decoration: BoxDecoration(
              color: hovered ? AppColors.rowHoverWarm : AppColors.surfaceRaised,
              borderRadius: AppRadius.brMd,
              border: Border.all(color: AppColors.finBillCardBorder),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onOpen,
                hoverColor: Colors.transparent,
                child: Padding(
                  padding: const EdgeInsets.all(
                    AppSpacing.sm + AppSpacing.xs / 2,
                  ),
                  child: _content(
                    l10n,
                    who,
                    muted,
                    amountText,
                    narrow,
                    hovered,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(
    AppLocalizations l10n,
    String who,
    TextStyle muted,
    Widget amountText,
    bool narrow,
    bool hovered,
  ) => Row(
    children: [
      Container(
        constraints: const BoxConstraints(
          minWidth: AppDimensions.finBillReceiptBadge,
          minHeight: AppDimensions.finBillReceiptBadge,
        ),
        padding: const EdgeInsets.all(AppSpacing.xs / 2),
        decoration: const BoxDecoration(
          color: AppColors.bleuArdoiseSoft,
          borderRadius: AppRadius.brSm,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.receipt_outlined,
              size: AppDimensions.detailMiniIconSize,
              color: AppColors.bleuArdoise,
            ),
            Text(
              AccountText.time(SchoolTime.wallClock(payment.paidAt), l10n),
              style: AppTypography.calendarCount.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
                fontWeight: FontWeight.w700,
                color: AppColors.bleuArdoise,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: AppSpacing.sm + AppSpacing.xs / 2),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              switch (payment.receiptNumber) {
                final number? => l10n.finBillAccountReceipt(number),
                null when payment.receiptIssued =>
                  l10n.finBillAccountReceiptIssued,
                null => l10n.finBillAccountReceiptPending,
              },
              style: AppTypography.finance.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (who.isNotEmpty) Text(who, style: muted),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (payment.cancelled)
                  _chip(
                    l10n.finBillAccountCancelled,
                    AppColors.error,
                    AppColors.gestureDangerSoft,
                  ),
                for (final a in payment.allocations) _allocation(l10n, a),
              ],
            ),
            if (narrow) ...[const SizedBox(height: AppSpacing.xs), amountText],
          ],
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      if (!narrow) ...[amountText, const SizedBox(width: AppSpacing.sm)],
      FinanceEyeButton(
        tooltip: l10n.finBillAccountOpenReceipt,
        onPressed: onOpen,
        hovered: hovered,
      ),
    ],
  );

  Widget _allocation(AppLocalizations l10n, AccountAllocation a) {
    final name = AccountText.shortFee(a.feeName);
    final dot = feeColor(a.feeKey);
    return switch (a.settled) {
      true => _chip(
        l10n.finBillAccountLineSettled(name),
        AppColors.finDashFeePaidInk,
        AppColors.finDashFeePaidFill,
        dot,
      ),
      false => _chip(
        l10n.finBillAccountLinePartial(name),
        AppColors.finDashFeePartialInk,
        AppColors.finDashFeePartialFill,
        dot,
      ),
      null => _chip(
        name,
        AppColors.textSecondary,
        AppColors.finBillUpcomingWash,
        dot,
      ),
    };
  }

  /// Une étiquette ; [dot] : la pastille carrée de la couleur du frais.
  static Widget _chip(String text, Color ink, Color soft, [Color? dot]) =>
      Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 4,
        ),
        decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dot != null) ...[
              Container(
                width: AppDimensions.finBillChipDot,
                height: AppDimensions.finBillChipDot,
                decoration: BoxDecoration(
                  color: dot,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.finDashPillDotRadius,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text(
                text,
                style: AppTypography.labelSmall.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
}
