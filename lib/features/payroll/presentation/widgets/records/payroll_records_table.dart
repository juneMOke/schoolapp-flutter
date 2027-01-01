import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_account.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_list_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_person_cell.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_contract_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un compte par ligne : reçu, dû, prêts, mois en cours, dernier paiement.
class PayrollRecordsTable extends StatelessWidget {
  final List<PayrollStaffAccount> accounts;
  final PayrollSnapshot snapshot;
  final Object? question;
  final ValueChanged<PayrollStaffAccount> onOpen;

  const PayrollRecordsTable({
    super.key,
    required this.accounts,
    required this.snapshot,
    required this.onOpen,
    this.question,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l10n = AppLocalizations.of(context)!;
      final full = box.maxWidth >= AppBreakpoints.payrollListFullMin;
      return PayrollListTable<PayrollStaffAccount>(
        items: accounts,
        question: question,
        keyOf: (account) => account.staffMemberId,
        accent: (account) =>
            account.isOwed ? AppColors.error : AppColors.gestureOk,
        onTap: onOpen,
        range: (l10n, from, to, total) =>
            l10n.payrollRecordsRange(from, to, total),
        columns: [
          PayrollColumn(l10n.payrollColAgent, flex: full ? 30 : 40),
          PayrollColumn(l10n.payrollRecordsColReceived, flex: 14, end: true),
          PayrollColumn(l10n.payrollRecordsOwed, flex: 14, end: true),
          PayrollColumn(l10n.payrollRecordsColLoans, flex: 12, end: true),
          if (full) ...[
            PayrollColumn(l10n.payrollRecordsColMonth, flex: 16, end: true),
            PayrollColumn(l10n.payrollRecordsColLast, flex: 18),
          ],
          PayrollColumn.eye,
        ],
        cells: (context, account) => [
          _person(account, below: _role(l10n, account)),
          _amounts(
            account.receivedByCurrency,
            AppColors.gestureOk,
            empty: l10n.payrollNoValue,
          ),
          _owed(l10n, account),
          _amounts(
            account.loansByCurrency,
            AppColors.gestureWarn,
            empty: l10n.payrollNoValue,
          ),
          if (full) ...[_month(l10n, account), _last(context, l10n, account)],
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: EteeloRowEyeButton(
              tooltip: l10n.payrollRecordsOpen(_name(account)),
              onPressed: () => onOpen(account),
              rowIsTarget: true,
            ),
          ),
        ],
        stacked: (context, account) => _stacked(l10n, account),
      );
    },
  );

  String _name(PayrollStaffAccount account) =>
      snapshot.member(account.staffMemberId)?.fullName ?? account.staffMemberId;

  Widget _person(PayrollStaffAccount account, {required Widget below}) =>
      Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
        child: PayrollPersonCell(
          member: snapshot.member(account.staffMemberId),
          fallback: account.staffMemberId,
          below: below,
        ),
      );

  static final TextStyle _muted = AppTypography.bodySmall.copyWith(
    color: AppColors.textSecondary,
  );

  Widget _role(AppLocalizations l10n, PayrollStaffAccount account) {
    final line = account.currentLine;
    final job = snapshot.member(account.staffMemberId)?.jobTitle?.trim() ?? '';
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (line == null)
          Text(l10n.payrollRecordsNotOnPayroll, style: _muted)
        else
          StaffContractBadge(kind: line.contractKind),
        if (job.isNotEmpty) Text(job, style: _muted),
      ],
    );
  }

  static Widget _amounts(
    Map<String, int> amounts,
    Color color, {
    required String empty,
  }) {
    if (amounts.isEmpty) {
      return Text(empty, textAlign: TextAlign.end, style: _muted);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final entry in amounts.entries)
          Text(
            PayrollLabels.money(entry.value, entry.key),
            textAlign: TextAlign.end,
            style: PayrollListTable.amount(color),
          ),
      ],
    );
  }

  Widget _owed(AppLocalizations l10n, PayrollStaffAccount account) =>
      account.isOwed
      ? _amounts(account.owedByCurrency, AppColors.error, empty: '')
      : Text(
          l10n.payrollRecordsUpToDate,
          textAlign: TextAlign.end,
          style: PayrollListTable.amount(AppColors.gestureOk),
        );

  /// Un net nul n'est pas « payé » : il n'y avait rien à verser.
  Widget _month(AppLocalizations l10n, PayrollStaffAccount account) {
    final line = account.currentLine;
    if (line == null || line.netInCents <= 0) {
      return Text(
        line == null ? l10n.payrollNoValue : l10n.payrollSettlementNothing,
        textAlign: TextAlign.end,
        style: _muted,
      );
    }
    final left = account.currentLeftInCents;
    return Text(
      left > 0
          ? l10n.payrollRecordsMonthToPay(
              PayrollLabels.money(left, line.currency),
            )
          : l10n.payrollRecordsMonthPaid,
      textAlign: TextAlign.end,
      style: PayrollListTable.amount(left > 0 ? null : AppColors.gestureOk),
    );
  }

  Widget _last(
    BuildContext context,
    AppLocalizations l10n,
    PayrollStaffAccount account,
  ) {
    final last = account.lastPayment;
    return Text(
      last == null
          ? l10n.payrollNoValue
          : [
              PayrollLabels.dated(context, last.paidAt),
              last.isArrears
                  ? l10n.payrollRecordsLastArrears
                  : l10n.payrollRecordsLastSalary,
            ].join(' · '),
      style: AppTypography.bodySmall,
    );
  }

  Widget _stacked(AppLocalizations l10n, PayrollStaffAccount account) {
    final received = [
      for (final entry in account.receivedByCurrency.entries)
        PayrollLabels.money(entry.value, entry.key),
    ].join(' + ');
    final loans = [
      for (final entry in account.loansByCurrency.entries)
        PayrollLabels.money(entry.value, entry.key),
    ].join(' + ');
    final job = snapshot.member(account.staffMemberId)?.jobTitle ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _person(account, below: Text(job, style: _muted)),
            ),
            _owed(l10n, account),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.md,
          children: [
            Text(
              received.isEmpty
                  ? l10n.payrollRecordsNothingReceived
                  : l10n.payrollRecordsReceivedAmount(received),
              style: _muted,
            ),
            if (loans.isNotEmpty)
              Text(
                l10n.payrollRecordsLoanLeft(loans),
                style: _muted.copyWith(
                  color: AppColors.gestureWarn,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
