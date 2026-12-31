import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_advance_request.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_advance_rules.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advances_register.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_hero.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'Avances & prêts : le circuit en une phrase, « Nouvelle
/// demande », et ce qui attend, court, et se retient ce mois-ci.
class PayrollAdvancesHero extends StatelessWidget {
  final double width;

  /// `null` pendant la lecture et en erreur : ni chiffres, ni geste.
  final PayrollState? state;

  /// `null` : le compte ne dépose pas de demande.
  final VoidCallback? onCreate;

  /// Amène au circuit de dépense.
  final VoidCallback? onCircuit;

  const PayrollAdvancesHero({
    super.key,
    required this.width,
    this.state,
    this.onCreate,
    this.onCircuit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = this.state;
    final onCreate = this.onCreate;
    final months = state == null
        ? 1
        : PayrollAdvanceRules.maxInstallmentsOf(state.snapshot);
    final register = state == null
        ? null
        : PayrollAdvancesRegister.of(state.snapshot);
    return PayrollHero(
      title: l10n.payrollLoansTitle,
      intro: months > 1
          ? l10n.payrollLoansIntro(months)
          : l10n.payrollLoansIntroAdvance,
      width: width,
      facts: [
        if (register != null)
          Text(
            [
              l10n.payrollLoansCount(register.requestCount),
              PayrollDebtLabels.currencies(l10n, _currencies(register)),
            ].join(' · '),
            style: PayrollHero.factStyle,
          ),
      ],
      // Ctrl+N vit sous la même garde que le bouton.
      action: onCreate == null
          ? null
          : PageActionShortcut(
              action: PageAction.create,
              onInvoke: onCreate,
              child: KubaBannerAction(
                label: l10n.payrollLoansNew,
                icon: Icons.add,
                onPressed: onCreate,
              ),
            ),
      tiles: register == null ? const [] : _tiles(context, l10n, register),
    );
  }

  List<String> _currencies(PayrollAdvancesRegister register) {
    final all = {
      for (final request in register.snapshot.advanceRequests)
        request.amount.currency,
      for (final advance in register.snapshot.advances) advance.amount.currency,
    }.toList()..sort();
    return all.isEmpty
        ? [PayrollDebtLabels.homeCurrency(register.snapshot)]
        : all;
  }

  List<PayrollHeroTile> _tiles(
    BuildContext context,
    AppLocalizations l10n,
    PayrollAdvancesRegister register,
  ) {
    final currencies = _currencies(register);
    String total(List<PayrollAdvanceRequest> requests) =>
        PayrollLabels.perCurrency(
          requests.map((r) => (r.amount.amountInCents, r.amount.currency)),
        ).join(' + ');
    final waiting = register.inStatus(ExpenseStatus.pending);
    final approved = register.inStatus(ExpenseStatus.approved);
    final lines = [
      for (final view in state!.history)
        if (view.month == state!.currentMonth) ...view.lines,
    ];
    return [
      PayrollHeroTile(
        icon: Icons.approval_outlined,
        label: l10n.payrollLoansTileApprove,
        accent: AppColors.orDoux,
        values: PayrollHeroTile.count(waiting.length),
        detail: waiting.isEmpty
            ? l10n.payrollLoansTileNoneWaiting
            : l10n.payrollLoansTileAsked(total(waiting)),
        onTap: waiting.isEmpty ? null : onCircuit,
      ),
      PayrollHeroTile(
        icon: Icons.payments_outlined,
        label: l10n.payrollLoansTilePay,
        accent: AppColors.orDoux,
        values: PayrollHeroTile.count(approved.length),
        detail: approved.isEmpty
            ? l10n.payrollLoansTileNonePay
            : l10n.payrollLoansTileApproved(total(approved)),
        onTap: approved.isEmpty ? null : onCircuit,
      ),
      PayrollHeroTile(
        icon: Icons.volunteer_activism_outlined,
        label: l10n.payrollAdvancesOutstanding,
        accent: AppColors.finDashTileUsd,
        values: PayrollHeroTile.money(
          currencies,
          (currency) => register.ongoing
              .where((a) => a.amount.currency == currency)
              .fold(0, (sum, a) => sum + a.remainingInCents),
        ),
        detail: l10n.payrollLoansTileOngoing(register.ongoing.length),
      ),
      PayrollHeroTile(
        icon: Icons.event_outlined,
        label: l10n.payrollLoansTileMonth(
          PayrollLabels.month(context, state!.currentMonth),
        ),
        accent: AppColors.finDashTileCdf,
        values: PayrollHeroTile.money(
          currencies,
          (currency) => lines
              .where((line) => line.currency == currency)
              .fold(0, (sum, line) => sum + line.advanceInCents),
        ),
        detail: l10n.payrollLoansTileMonthHint,
      ),
    ];
  }
}
