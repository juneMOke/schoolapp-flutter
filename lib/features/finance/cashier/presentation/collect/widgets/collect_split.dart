import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Où va le montant tapé : chaque tranche ouverte, la plus ancienne d'abord,
/// ce qu'elle reçoit et ce qui lui reste. Elle suit la frappe ; rien ne s'y
/// saisit.
class CollectSplit extends StatelessWidget {
  final CollectLine line;
  final CollectOutcome? outcome;

  const CollectSplit({super.key, required this.line, required this.outcome});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shares =
        outcome?.shares ??
        [for (final i in line.installments) CollectShare(i, 0)];
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.finCollectSplitTitle,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final s in shares) _row(l10n, s),
        ],
      ),
    );
  }

  Widget _row(AppLocalizations l10n, CollectShare s) {
    String money(int cents) =>
        MoneyFormat.compact(Money(cents, line.feeCurrency));
    final touched = s.cents > 0;
    final day = AccountText.dayOf(s.installment.dueAt);
    final name = l10n.finBillAccountInstallment(
      CollectLook.rank(line.fee, s.installment),
    );
    final ink = !touched
        ? AppColors.textSecondary
        : s.settles
        ? AppColors.feeStatusPaid
        : AppColors.feeStatusPartial;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs + AppSpacing.xs / 2),
      child: Row(
        children: [
          Icon(
            !touched
                ? Icons.radio_button_unchecked
                : s.settles
                ? Icons.check_circle
                : Icons.timelapse,
            size: AppDimensions.finCollectCheckIcon,
            color: ink,
          ),
          const SizedBox(width: AppSpacing.sm),
          // Côte à côte quand ils tiennent, le montant dessous sinon.
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              children: [
                Text(
                  day == null
                      ? name
                      : '$name · ${AccountText.shortDay(day, l10n)}',
                  style: CollectLook.text(
                    touched ? AppColors.financeInk : AppColors.textSecondary,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: !touched
                            ? l10n.finCollectSplitLeft(money(s.leftCents))
                            : s.settles
                            ? l10n.finCollectSettled
                            : l10n.finCollectPartLeft(money(s.leftCents)),
                        style: AppTypography.labelSmall.copyWith(color: ink),
                      ),
                      if (touched)
                        TextSpan(
                          text: '   ${money(s.cents)}',
                          style: CollectLook.text(ink, weight: FontWeight.w700),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
