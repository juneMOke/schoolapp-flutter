import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_section_head.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_payment_tile.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc D6 : « Derniers paiements », une frise par jour (« Aujourd'hui »,
/// « jeudi 3 septembre 2026 »), du plus récent au plus ancien.
class AccountPaymentsPanel extends StatelessWidget {
  final List<AccountPayment> payments;
  final DateTime today;
  final ValueChanged<AccountPayment> onOpen;

  const AccountPaymentsPanel({
    super.key,
    required this.payments,
    required this.today,
    required this.onOpen,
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
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EteeloSectionHead(
              icon: Icons.receipt_long_outlined,
              title: l10n.finBillAccountPayments,
              subtitle: payments.isEmpty
                  ? null
                  : l10n.finBillAccountPaymentsHint(payments.length),
            ),
            const Divider(height: AppSpacing.xl, color: AppColors.border),
            if (payments.isEmpty)
              Text(
                l10n.finBillAccountNoPayments,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
            else
              for (final day in days.entries) ...[
                _dayHead(l10n, day.key),
                for (final p in day.value)
                  _Rail(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AccountPaymentTile(
                        payment: p,
                        onOpen: () => onOpen(p),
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
                width: AppDimensions.finBillAccountDayDot / 4,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              isToday
                  ? l10n.finBillAccountToday
                  : AccountText.weekdayLong(day, l10n),
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.textPrimary,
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

  const _Rail({required this.child});

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned(
        left: AppDimensions.finBillAccountDayDot / 2,
        top: 0,
        bottom: 0,
        child: SizedBox(width: 1, child: ColoredBox(color: AppColors.border)),
      ),
      Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppDimensions.finBillAccountDayDot + AppSpacing.sm,
        ),
        child: child,
      ),
    ],
  );
}
