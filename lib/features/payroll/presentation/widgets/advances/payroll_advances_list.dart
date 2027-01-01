import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/layout/leading_trailing_row.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_advance_rules.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advance_repayment.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advance_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advances_register.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_advance_status_pill.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_list_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_person_cell.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le registre : les avances décaissées avec leur remboursement, et les
/// demandes closes, montant barré et motif à la place de la jauge.
class PayrollAdvancesList extends StatelessWidget {
  final List<PayrollAdvanceEntry> entries;
  final PayrollSnapshot snapshot;
  final PayrollMonthView view;
  final Object? question;
  final ValueChanged<SalaryAdvance> onOpen;

  /// `null` : la session ne peut rien annuler.
  final ValueChanged<SalaryAdvance>? onCancel;

  const PayrollAdvancesList({
    super.key,
    required this.entries,
    required this.snapshot,
    required this.view,
    required this.onOpen,
    required this.onCancel,
    this.question,
  });

  static final TextStyle _muted = AppTypography.bodySmall.copyWith(
    color: AppColors.textSecondary,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l10n = AppLocalizations.of(context)!;
      final full = box.maxWidth >= AppBreakpoints.payrollListFullMin;
      return PayrollListTable<PayrollAdvanceEntry>(
        items: entries,
        question: question,
        keyOf: (entry) => entry.key,
        accent: _accent,
        onTap: (entry) {
          if (entry.advance case final advance?) onOpen(advance);
        },
        range: (l10n, from, to, total) =>
            l10n.payrollLoansRange(from, to, total),
        columns: [
          PayrollColumn(l10n.payrollColAgent, flex: full ? 28 : 34),
          if (full) PayrollColumn(l10n.payrollLoansColPaid, flex: 12),
          PayrollColumn(l10n.payrollAdvanceColAmount, flex: 12, end: true),
          if (full) PayrollColumn(l10n.payrollAdvanceColSchedule, flex: 16),
          PayrollColumn(l10n.payrollAdvanceColRepayment, flex: full ? 20 : 26),
          PayrollColumn(l10n.payrollAdvanceColStatus, flex: full ? 14 : 20),
          PayrollColumn.eye,
        ],
        cells: (context, entry) => [
          _gap(_person(l10n, entry)),
          if (full) Text(_date(context, l10n, entry), style: _muted),
          _amount(entry),
          if (full) _schedule(context, l10n, entry),
          _gap(_repayment(l10n, entry)),
          _status(l10n, entry),
          _end(l10n, entry),
        ],
        stacked: (context, entry) => _stacked(l10n, entry),
      );
    },
  );

  /// De l'air avant la colonne suivante, alignée à gauche elle aussi.
  static Widget _gap(Widget child) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
    child: child,
  );

  Color _accent(PayrollAdvanceEntry entry) {
    final advance = entry.advance;
    if (advance == null || advance.isRefused) return AppColors.error;
    if (advance.isCancelled) return AppColors.gestureNeutral;
    return advance.isSettled ? AppColors.gestureOk : AppColors.gestureWarn;
  }

  String _name(PayrollAdvanceEntry entry) =>
      snapshot.member(entry.staffMemberId)?.fullName ?? entry.staffMemberId;

  Widget _person(AppLocalizations l10n, PayrollAdvanceEntry entry) {
    final advance = entry.advance;
    final request = entry.request;
    return PayrollPersonCell(
      member: snapshot.member(entry.staffMemberId),
      fallback: entry.staffMemberId,
      below: Text(
        [
          ?request?.number,
          PayrollAdvanceTexts.kind(
            l10n,
            advance?.installments ?? request!.block.installments,
          ),
          if (advance != null) ...[
            PayrollLabels.reason(l10n, advance.reason),
            PayrollLabels.mode(l10n, advance.mode).toLowerCase(),
          ] else
            ?PayrollAdvanceTexts.reasonOf(l10n, request!),
        ].join(' · '),
        style: _muted,
      ),
    );
  }

  String _date(
    BuildContext context,
    AppLocalizations l10n,
    PayrollAdvanceEntry entry,
  ) {
    final advance = entry.advance;
    return advance == null
        ? l10n.payrollNoValue
        : PayrollLabels.dated(context, advance.grantedOn);
  }

  Widget _amount(PayrollAdvanceEntry entry) {
    final closed = entry.advance == null;
    return Text(
      MoneyFormat.format(entry.advance?.amount ?? entry.request!.amount),
      textAlign: TextAlign.end,
      style: PayrollListTable.amount(
        closed ? AppColors.textMutedAa : null,
      ).copyWith(decoration: closed ? TextDecoration.lineThrough : null),
    );
  }

  Widget _schedule(
    BuildContext context,
    AppLocalizations l10n,
    PayrollAdvanceEntry entry,
  ) {
    final advance = entry.advance;
    if (advance == null) return Text(l10n.payrollNoValue, style: _muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          PayrollAdvanceTexts.schedule(
            l10n,
            advance.amount,
            advance.installments,
          ),
          style: AppTypography.bodyMedium,
        ),
        Text(
          l10n.payrollLoansFrom(
            PayrollLabels.month(context, advance.firstMonth),
          ),
          style: _muted,
        ),
      ],
    );
  }

  Widget _repayment(AppLocalizations l10n, PayrollAdvanceEntry entry) {
    final advance = entry.advance;
    if (advance != null) return PayrollAdvanceRepayment(advance: advance);
    final request = entry.request!;
    return Text(
      request.status == ExpenseStatus.retracted
          ? l10n.payrollAdvanceRetractedNote
          : request.decisionReason ?? l10n.payrollNoValue,
      style: _muted,
    );
  }

  Widget _status(AppLocalizations l10n, PayrollAdvanceEntry entry) {
    final advance = entry.advance;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: advance == null
          ? PayrollTag(
              l10n.payrollAdvanceStatusRefused,
              Icons.close_rounded,
              AppColors.error,
              AppColors.gestureDangerSoft,
            ).pill()
          : PayrollAdvanceStatusPill(
              status: PayrollAdvanceRules.statusOf(advance, view, snapshot),
              advance: advance,
            ),
    );
  }

  /// L'œil ; à sa place, l'annulation d'une avance accordée en direct que rien
  /// n'a encore retenue. Née d'une dépense, l'avance suit sa dépense (B5).
  Widget _end(AppLocalizations l10n, PayrollAdvanceEntry entry) {
    final advance = entry.advance;
    if (advance == null) return const SizedBox.shrink();
    final cancellable =
        onCancel != null &&
        advance.isLive &&
        advance.expenseId == null &&
        !PayrollAdvanceRules.hasFrozenDeduction(snapshot, advance);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: cancellable
          ? IconButton(
              tooltip: l10n.payrollAdvanceCancel,
              icon: const Icon(Icons.undo),
              onPressed: () => onCancel!(advance),
            )
          : EteeloRowEyeButton(
              tooltip: l10n.payrollLoansOpen(_name(entry)),
              onPressed: () => onOpen(advance),
              rowIsTarget: true,
            ),
    );
  }

  Widget _stacked(AppLocalizations l10n, PayrollAdvanceEntry entry) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      LeadingTrailingRow(
        gap: AppSpacing.md,
        leading: _person(l10n, entry),
        trailing: _amount(entry),
      ),
      _repayment(l10n, entry),
      Row(
        children: [
          Expanded(child: _status(l10n, entry)),
          _end(l10n, entry),
        ],
      ),
    ],
  );
}
