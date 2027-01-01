import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_account.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_records_query.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_records_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_filter_bar.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_hero.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste des dossiers : quatre chiffres, un filtre, un compte par ligne.
class PayrollRecordsList extends StatelessWidget {
  final double width;
  final PayrollPaymentLedger ledger;
  final List<PayrollStaffAccount> accounts;
  final String currentMonth;
  final PayrollRecordsQuery query;
  final ValueChanged<PayrollRecordsQuery> onQuery;
  final ValueChanged<PayrollStaffAccount> onOpen;

  const PayrollRecordsList({
    super.key,
    required this.width,
    required this.ledger,
    required this.accounts,
    required this.currentMonth,
    required this.query,
    required this.onQuery,
    required this.onOpen,
  });

  void _filter(PayrollRecordsFilter filter) =>
      onQuery(PayrollRecordsQuery(filter: filter, text: query.text));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shown = query.apply(accounts, ledger.snapshot);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        PayrollHero(
          title: l10n.payrollRecordsTitle,
          intro: l10n.payrollRecordsIntro,
          width: width,
          tiles: accounts.isEmpty ? const [] : _tiles(l10n),
        ),
        if (accounts.isEmpty)
          EteeloEmptyResult(
            label: l10n.payrollRecordsNoStaff,
            description: l10n.payrollRecordsNoStaffHint,
            medallionIcon: Icons.groups_outlined,
            fullWidthCard: true,
          )
        else ...[
          _filters(l10n),
          if (shown.isEmpty)
            EteeloEmptyResult(
              label: l10n.payrollRecordsNoMatch,
              description: l10n.payrollRecordsNoMatchHint,
              fullWidthCard: true,
              primaryAction: EteeloButton.secondary(
                label: l10n.payrollShowAll,
                onPressed: () => onQuery(const PayrollRecordsQuery()),
                fullWidth: false,
              ),
            )
          else
            PayrollRecordsTable(
              accounts: shown,
              snapshot: ledger.snapshot,
              question: query,
              onOpen: onOpen,
            ),
        ],
      ],
    );
  }

  List<PayrollHeroTile> _tiles(AppLocalizations l10n) {
    int sum(Map<String, int> Function(PayrollStaffAccount) of, String c) =>
        accounts.fold(0, (total, a) => total + (of(a)[c] ?? 0));
    List<String> currencies(Map<String, int> Function(PayrollStaffAccount) of) {
      final all = {for (final a in accounts) ...of(a).keys}.toList()..sort();
      return all.isEmpty
          ? [PayrollDebtLabels.homeCurrency(ledger.snapshot)]
          : all;
    }

    final owed = accounts.where((a) => a.isOwed).length;
    final loans = accounts.where((a) => a.hasLoans).length;
    bool on(PayrollRecordsFilter filter) => query.filter == filter;
    return [
      PayrollHeroTile(
        icon: Icons.groups_outlined,
        label: l10n.payrollRecordsTileStaff,
        accent: AppColors.orDoux,
        values: PayrollHeroTile.count(accounts.length),
        detail: l10n.payrollRecordsTileStaffHint,
        selected: on(PayrollRecordsFilter.all),
        onTap: () => _filter(PayrollRecordsFilter.all),
      ),
      PayrollHeroTile(
        icon: Icons.schedule_rounded,
        label: l10n.payrollRecordsOwed,
        accent: AppColors.finDashTrendDownInk,
        // La dette de l'école : la même que dans les Arriérés.
        values: PayrollHeroTile.money(
          currencies((a) => a.owedByCurrency),
          ledger.totalDueInCents,
        ),
        detail: l10n.payrollRecordsToSettle(owed),
        selected: on(PayrollRecordsFilter.owed),
        onTap: () => _filter(PayrollRecordsFilter.owed),
      ),
      PayrollHeroTile(
        icon: Icons.volunteer_activism_outlined,
        label: l10n.payrollRecordsLoans,
        accent: AppColors.orDoux,
        values: PayrollHeroTile.money(
          currencies((a) => a.loansByCurrency),
          (c) => sum((a) => a.loansByCurrency, c),
        ),
        detail: l10n.payrollRecordsStaffCount(loans),
        selected: on(PayrollRecordsFilter.loans),
        onTap: () => _filter(PayrollRecordsFilter.loans),
      ),
      PayrollHeroTile(
        icon: Icons.payments_outlined,
        label: l10n.payrollRecordsReceived(currentMonth.substring(0, 4)),
        accent: AppColors.finDashTileCdf,
        values: PayrollHeroTile.money(
          currencies((a) => a.receivedByCurrency),
          (c) => sum((a) => a.receivedByCurrency, c),
        ),
        detail: l10n.payrollRecordsReceivedHint,
      ),
    ];
  }

  Widget _filters(AppLocalizations l10n) =>
      PayrollFilterBar<PayrollRecordsFilter>(
        filterLabel: l10n.payrollRecordsFilter,
        selected: query.filter,
        onSelected: _filter,
        text: query.text,
        onText: (text) =>
            onQuery(PayrollRecordsQuery(filter: query.filter, text: text)),
        options: [
          for (final (filter, label, dot) in [
            (PayrollRecordsFilter.all, l10n.payrollFilterAll, null),
            (
              PayrollRecordsFilter.owed,
              l10n.payrollRecordsOwed,
              AppColors.error,
            ),
            (
              PayrollRecordsFilter.loans,
              l10n.payrollRecordsFilterLoans,
              AppColors.gestureWarn,
            ),
            (
              PayrollRecordsFilter.upToDate,
              l10n.payrollRecordsUpToDate,
              AppColors.gestureOk,
            ),
          ])
            (
              value: filter,
              label: label,
              dot: dot,
              count: accounts.where(filter.keeps).length,
            ),
        ],
      );
}
