import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_list_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les arriérés créés à la main : nature et période, pour qui, combien, ce qui
/// reste dû, où ça en est.
class PayrollManualArrearsTable extends StatelessWidget {
  final List<ManualArrear> arrears;
  final PayrollSnapshot snapshot;
  final Object? question;
  final PayrollRowFlash? flash;
  final ValueChanged<ManualArrear> onOpen;

  const PayrollManualArrearsTable({
    super.key,
    required this.arrears,
    required this.snapshot,
    required this.onOpen,
    this.question,
    this.flash,
  });

  /// « KALALA MUTOMBO Didier », « … et 2 autres ».
  static String agents(
    AppLocalizations l10n,
    PayrollSnapshot snapshot,
    ManualArrear arrear,
  ) {
    final ids = arrear.staffMemberIds;
    if (ids.isEmpty) return '—';
    final first = snapshot.member(ids.first)?.fullName ?? ids.first;
    return ids.length == 1
        ? first
        : l10n.payrollManualAgentsMore(first, ids.length - 1);
  }

  static String reference(AppLocalizations l10n, ManualArrear arrear) =>
      arrear.reference ?? l10n.payrollManualNumberPending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PayrollListTable<ManualArrear>(
      nested: true,
      items: arrears,
      question: question,
      flash: flash,
      keyOf: (arrear) => arrear.id,
      onTap: onOpen,
      accent: (arrear) => PayrollDebtLabels.status(l10n, arrear).first.ink,
      range: (l10n, from, to, total) => l10n.payrollListRange(from, to, total),
      columns: [
        PayrollColumn(l10n.payrollManualColArrear, flex: 26),
        PayrollColumn(l10n.payrollManualColAgents, flex: 28),
        PayrollColumn(l10n.payrollManualColTotal, flex: 13, end: true),
        PayrollColumn(l10n.payrollManualColLeft, flex: 14, end: true),
        PayrollColumn(l10n.payrollManualColStatus, flex: 22),
        PayrollColumn.eye,
      ],
      cells: (context, arrear) => [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
          child: _what(context, l10n, arrear),
        ),
        _who(l10n, arrear),
        _money(arrear.totalInCents, arrear.currency),
        _left(l10n, arrear),
        _status(l10n, arrear),
        _eye(l10n, arrear),
      ],
      stacked: (context, arrear) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _who(l10n, arrear)),
              const SizedBox(width: AppSpacing.sm),
              _money(arrear.totalInCents, arrear.currency),
            ],
          ),
          _what(context, l10n, arrear),
          _status(l10n, arrear),
          if (arrear.status == ManualArrearStatus.approved)
            Text(
              l10n.payrollManualLeft(
                PayrollLabels.money(arrear.remainingInCents, arrear.currency),
              ),
              style: EteeloColumnTableRow.figures(color: AppColors.error),
            ),
        ],
      ),
    );
  }

  Widget _what(
    BuildContext context,
    AppLocalizations l10n,
    ManualArrear arrear,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.xs,
    children: [
      PayrollDebtLabels.nature(l10n, arrear.nature).pill(),
      Text(
        '${PayrollDebtLabels.monthTitle(context, arrear.originMonth)} · '
        '${reference(l10n, arrear)}',
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
    ],
  );

  Widget _who(AppLocalizations l10n, ManualArrear arrear) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        agents(l10n, snapshot, arrear),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelLarge.copyWith(color: AppColors.textPrimary),
      ),
      if (arrear.reason?.trim() case final reason? when reason.isNotEmpty)
        Text(
          reason,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
    ],
  );

  Widget _money(int cents, String currency, {Color? color}) => Text(
    PayrollLabels.money(cents, currency),
    textAlign: TextAlign.end,
    style: PayrollListTable.amount(color),
  );

  /// Rien n'est dû tant que la direction n'a pas approuvé.
  Widget _left(AppLocalizations l10n, ManualArrear arrear) =>
      arrear.status == ManualArrearStatus.approved
      ? _money(arrear.remainingInCents, arrear.currency, color: AppColors.error)
      : Text(
          l10n.payrollNoValue,
          textAlign: TextAlign.end,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        );

  Widget _status(AppLocalizations l10n, ManualArrear arrear) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (final tag in PayrollDebtLabels.status(l10n, arrear)) tag.pill(),
    ],
  );

  Widget _eye(AppLocalizations l10n, ManualArrear arrear) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: EteeloRowEyeButton(
      tooltip: l10n.payrollManualOpen(reference(l10n, arrear)),
      onPressed: () => onOpen(arrear),
      rowIsTarget: true,
    ),
  );
}
