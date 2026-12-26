import 'package:school_app_flutter/features/payroll/domain/entities/staff_pay_profile.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sous le nom de l'agent : par où il est payé, et son mois en trois
/// chiffres quand on vient d'un ordre.
class SalaryAgentHeader extends StatelessWidget {
  final StaffPayProfile profile;
  final SalaryOrder? order;
  final SalaryAgent? agent;

  const SalaryAgentHeader({
    super.key,
    required this.profile,
    required this.order,
    required this.agent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final order = this.order;
    final agent = this.agent;
    final mode = agent?.mode ?? profile.preferredMode ?? PayoutMode.cash;
    final channel = SalaryLabels.channel(
      l10n,
      mode,
      operator: profile.operator,
      bankName: profile.bankName,
    );
    final number = switch (mode) {
      PayoutMode.mobileMoney => profile.payoutPhone,
      PayoutMode.bank => profile.bankAccount,
      PayoutMode.cash => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.depSalAgentPaidBy(
            [
              channel,
              if ((number ?? '').trim().isNotEmpty) number!.trim(),
            ].join(' · '),
          ),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.kubaBannerOnMuted,
          ),
        ),
        if (order != null && agent != null) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _tile(
                l10n.depSalAgentNet(PayrollLabels.month(context, order.month)),
                agent.netInCents,
                agent.currency,
                AppColors.kubaBannerOn,
              ),
              if (order.isValidated) ...[
                _tile(
                  l10n.depSalAgentReceived,
                  agent.paidInCents,
                  agent.currency,
                  AppColors.depTileDisbursed,
                ),
                _tile(
                  l10n.depSalAgentLeft,
                  agent.remainingInCents,
                  agent.currency,
                  AppColors.depTileToVisa,
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _tile(String label, int cents, String currency, Color ink) =>
      Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.enrollmentBannerTabTray,
          borderRadius: AppRadius.brSm,
          border: Border.all(color: AppColors.calendarBannerTileBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.kubaBannerOnMuted,
              ),
            ),
            Text(
              MoneyFormat.format(Money(cents, currency)),
              style: AppTypography.titleMedium.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}
