import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_debt_register.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_links.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/arrears/payroll_arrears_query.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_hero.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau des Arriérés : combien d'agents, depuis quand, et la dette par
/// origine. Chaque tuile pose son filtre.
class PayrollArrearsHero extends StatelessWidget {
  final double width;

  /// `null` pendant la lecture, et en erreur.
  final PayrollDebtRegister? register;
  final PayrollArrearsFilter filter;
  final bool canCreate;
  final ValueChanged<PayrollArrearsFilter>? onFilter;

  const PayrollArrearsHero({
    super.key,
    required this.width,
    this.register,
    this.filter = PayrollArrearsFilter.all,
    this.canCreate = false,
    this.onFilter,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final register = this.register;
    final oldest = register?.oldestMonth;
    void create() => PayrollLinks.go(context, PayrollLinks.createArrear());
    return PayrollHero(
      title: l10n.payrollArrearsTitle,
      intro: l10n.payrollDebtIntro,
      width: width,
      facts: [
        if (register != null)
          Text(
            [
              l10n.payrollDebtAgents(register.debtors.length),
              if (register.currencies.isNotEmpty)
                PayrollDebtLabels.currencies(l10n, register.currencies),
            ].join(' · '),
            style: PayrollHero.factStyle,
          ),
        if (register != null && oldest != null)
          PayrollTag(
            l10n.payrollDebtOldest(
              PayrollLabels.month(context, oldest),
              l10n.payrollArrearsAge(
                PayrollMonth.between(oldest, register.currentMonth),
              ),
            ),
            Icons.event_outlined,
            AppColors.error,
            AppColors.gestureDangerSoft,
          ).pill(maxLines: 2),
      ],
      action: canCreate
          ? PageActionShortcut(
              action: PageAction.create,
              onInvoke: create,
              child: KubaBannerAction(
                label: l10n.payrollDebtCreate,
                icon: Icons.add,
                onPressed: create,
              ),
            )
          : null,
      tiles: register == null ? const [] : _tiles(context, l10n, register),
    );
  }

  List<PayrollHeroTile> _tiles(
    BuildContext context,
    AppLocalizations l10n,
    PayrollDebtRegister register,
  ) {
    final currencies = register.currencies.isEmpty
        ? [PayrollDebtLabels.homeCurrency(register.ledger.snapshot)]
        : register.currencies;
    PayrollHeroTile tile(
      PayrollArrearsFilter value,
      IconData icon,
      String label,
      Color accent,
      String detail, {
      int Function(String currency)? sum,
    }) => PayrollHeroTile(
      icon: icon,
      label: label,
      accent: accent,
      values: PayrollHeroTile.money(
        currencies,
        sum ?? (c) => register.sumIn(c, origins: value.origins),
      ),
      detail: detail,
      selected: filter == value,
      onTap: onFilter == null ? null : () => onFilter!(value),
    );

    final pending = register.currentMonthDue;
    return [
      tile(
        PayrollArrearsFilter.all,
        Icons.schedule_rounded,
        l10n.payrollArrearsDebt,
        AppColors.orDoux,
        pending.isEmpty
            ? l10n.payrollDebtTileAll
            : l10n.payrollDebtTileCurrent(
                [
                  for (final entry in pending.entries)
                    PayrollLabels.money(entry.value, entry.key),
                ].join(' + '),
                PayrollLabels.month(context, register.currentMonth),
              ),
        // La dette de l'école, la même que dans Paiements et Dossiers.
        sum: register.totalIn,
      ),
      tile(
        PayrollArrearsFilter.deferred,
        Icons.percent_rounded,
        l10n.payrollArrearsDeferred,
        AppColors.orDoux,
        l10n.payrollDebtTileDeferred,
      ),
      tile(
        PayrollArrearsFilter.unpaid,
        Icons.cancel_outlined,
        l10n.payrollDebtUnpaid,
        AppColors.finDashTrendDownInk,
        l10n.payrollDebtTileUnpaid,
      ),
      tile(
        PayrollArrearsFilter.manual,
        Icons.history_rounded,
        l10n.payrollDebtManual,
        AppColors.finDashTileMm,
        l10n.payrollDebtTileManual,
      ),
    ];
  }
}
