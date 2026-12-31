import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_list_table.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_debt.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_debt_register.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le pied du registre : la somme des lignes montrées, et de quoi elle est
/// faite.
class PayrollArrearsTotal extends StatelessWidget {
  final PayrollDebtRegister register;
  final List<PayrollDebtor> debtors;

  const PayrollArrearsTotal({
    super.key,
    required this.register,
    required this.debtors,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencies = {
      for (final debtor in debtors) ...debtor.currencies,
    }.toList()..sort();
    String? part(Set<PayrollDebtOrigin> origins, String Function(String) text) {
      final sums = [
        for (final currency in currencies)
          if (register.sumIn(currency, origins: origins, among: debtors)
              case final sum when sum > 0)
            PayrollLabels.money(sum, currency),
      ];
      return sums.isEmpty ? null : text(sums.join(' + '));
    }

    final detail = [
      ?part(const {PayrollDebtOrigin.deferred}, l10n.payrollDebtTotalDeferred),
      ?part(const {
        PayrollDebtOrigin.unpaid,
        PayrollDebtOrigin.partial,
      }, l10n.payrollDebtTotalUnpaid),
      ?part(const {PayrollDebtOrigin.manual}, l10n.payrollDebtTotalManual),
    ].join(' · ');
    return Container(
      color: AppColors.gestureNeutralSoft,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.payrollDebtTotal(debtors.length),
                  style: AppTypography.titleSmall,
                ),
                Text(
                  detail,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final currency in currencies)
                Text(
                  PayrollLabels.money(
                    register.sumIn(currency, among: debtors),
                    currency,
                  ),
                  style: PayrollListTable.amount(AppColors.error),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
