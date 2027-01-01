import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_debt_register.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_links.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Combien l'école doit, sur quels mois, et le bouton pour le régler : le même
/// compte que le bandeau et la liste.
class PayrollArrearsAlert extends StatelessWidget {
  final PayrollDebtRegister register;
  final bool canPay;

  const PayrollArrearsAlert({
    super.key,
    required this.register,
    required this.canPay,
  });

  static const int _shownMonths = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final amount = [
      for (final currency in register.currencies)
        if (register.sumIn(currency) case final sum when sum > 0)
          PayrollLabels.money(sum, currency),
    ].join(' + ');
    final months = {
      for (final debtor in register.debtors)
        for (final debt in debtor.debts) debt.month,
    }.toList()..sort();
    final named = [
      for (final month in months.take(_shownMonths))
        PayrollLabels.month(context, month),
      if (months.length > _shownMonths)
        l10n.payrollDebtMoreMonths(months.length - _shownMonths),
    ].join(', ');
    final text = Row(
      children: [
        Container(
          width: AppDimensions.payrollCalloutIcon,
          height: AppDimensions.payrollCalloutIcon,
          decoration: const BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brMd,
          ),
          child: const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.gestureWarn,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.payrollArrearsBanner(register.debtors.length, amount),
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.gestureWarn,
                ),
              ),
              Text(
                l10n.payrollDebtAlertDetail(named),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final action = canPay
        ? KubaButton(
            label: l10n.payrollDebtPayAll,
            icon: Icons.payments_outlined,
            onPressed: () => PayrollLinks.go(
              context,
              AppRoutesNames.hrPayrollPayArrearsPath(),
            ),
          )
        : null;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.gestureWarnSoft,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.orDoux),
      ),
      child: LayoutBuilder(
        builder: (context, box) =>
            box.maxWidth < AppBreakpoints.dataTableCardsMax
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  text,
                  if (action != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: action,
                    ),
                ],
              )
            : Row(
                spacing: AppSpacing.md,
                children: [
                  Expanded(child: text),
                  ?action,
                ],
              ),
      ),
    );
  }
}
