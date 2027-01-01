import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_section_head.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_flash.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_payment_tile.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_panel.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_section_rule.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc D6 : « Derniers paiements », une frise par jour (« Aujourd'hui »,
/// « jeudi 3 septembre 2026 »), du plus récent au plus ancien.
class AccountPaymentsPanel extends StatelessWidget {
  final List<AccountPayment> payments;
  final DateTime today;
  final ValueChanged<AccountPayment> onOpen;
  final Color Function(String? feeKey) feeColor;
  final AccountFlash? flash;

  const AccountPaymentsPanel({
    super.key,
    required this.payments,
    required this.today,
    required this.onOpen,
    required this.feeColor,
    this.flash,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = <DateTime, List<AccountPayment>>{};
    for (final p in payments) {
      final local = SchoolTime.wallClock(p.paidAt);
      (days[DateTime(local.year, local.month, local.day)] ??= []).add(p);
    }
    return CashierPanel(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.finBillRowInset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EteeloSectionHead(
              compact: true,
              badgeSize: AppDimensions.finBillAccountHeadBadge,
              subtitleSize: AppTypography.bodySmall.fontSize,
              icon: Icons.receipt_long_outlined,
              tone: AppColors.bleuArdoise,
              soft: AppColors.finFeesIconBlueSoft,
              title: l10n.finBillAccountPayments,
              subtitle: payments.isEmpty
                  ? null
                  : l10n.finBillAccountPaymentsHint(payments.length),
            ),
            const CashierSectionRule(),
            if (payments.isEmpty)
              Text(
                l10n.finBillAccountNoPayments,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
            else
              for (final day in days.entries) ...[
                _Rail(fromDot: true, child: _dayHead(l10n, day.key)),
                for (final p in day.value)
                  _Rail(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AccountPaymentTile(
                        payment: p,
                        onOpen: () => onOpen(p),
                        feeColor: feeColor,
                        flash: flash?.ofPayment(p.id),
                        flashTrigger: flash,
                      ),
                    ),
                  ),
              ],
          ],
        ),
      ),
    );
  }

  Widget _dayHead(AppLocalizations l10n, DateTime day) {
    final isToday =
        day.year == today.year &&
        day.month == today.month &&
        day.day == today.day;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: AppDimensions.finBillAccountDayDot,
            height: AppDimensions.finBillAccountDayDot,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isToday ? AppColors.terreCuite : AppColors.bleuArdoise,
                width: AppDimensions.finBillAccountDayDot / 5,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              isToday
                  ? l10n.finBillAccountToday
                  : AccountText.weekdayLong(day, l10n),
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Le trait vertical de la frise, sous le point du jour. Peint derrière le
/// reçu (pas de hauteur intrinsèque : le reçu se met en page librement).
class _Rail extends StatelessWidget {
  final Widget child;

  /// La ligne du jour : le trait part du point, pas du haut.
  final bool fromDot;

  const _Rail({required this.child, this.fromDot = false});

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        left: AppDimensions.finBillAccountDayDot / 2 - 1,
        top: fromDot ? AppSpacing.md : 0,
        bottom: 0,
        child: const SizedBox(
          width: 2,
          child: ColoredBox(color: AppColors.finBillRail),
        ),
      ),
      Padding(
        // La ligne du jour porte déjà son point, sur le trait.
        padding: EdgeInsetsDirectional.only(
          start: fromDot
              ? 0
              : AppDimensions.finBillAccountDayDot + AppSpacing.sm,
        ),
        child: child,
      ),
    ],
  );
}
