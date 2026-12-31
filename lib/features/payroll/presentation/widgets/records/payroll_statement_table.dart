import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_account.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settlement.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_settlement_pill.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_gauge.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_list_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le relevé, un mois par ligne ; toucher un mois affiche sa fiche.
class PayrollStatementTable extends StatelessWidget {
  final List<PayrollStatementRow> rows;
  final String selected;
  final ValueChanged<String> onSelect;

  const PayrollStatementTable({
    super.key,
    required this.rows,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PayrollListTable<PayrollStatementRow>(
      nested: true,
      items: rows,
      keyOf: (row) => row.month.month,
      isSelected: (row) => row.month.month == selected,
      onTap: (row) => onSelect(row.month.month),
      accent: (row) => row.standing == null
          ? AppColors.gestureNeutral
          : row.leftInCents > 0
          ? AppColors.error
          : AppColors.gestureOk,
      range: (l10n, from, to, total) => l10n.payrollListRange(from, to, total),
      columns: [
        PayrollColumn(l10n.payrollRecordColMonth, flex: 20),
        PayrollColumn(l10n.payrollRecordColDue, flex: 20),
        PayrollColumn(l10n.payrollRecordReceived, flex: 14, end: true),
        PayrollColumn(l10n.payrollRecordColLeft, flex: 14, end: true),
        PayrollColumn(l10n.payrollRecordColPayments, flex: 18),
        PayrollColumn(l10n.payrollRecordColBalance, flex: 14, end: true),
      ],
      cells: (context, row) => [
        _month(context, l10n, row),
        _due(row),
        _amount(
          row.receivedInCents > 0 ? _money(row, row.receivedInCents) : '—',
          row.receivedInCents > 0
              ? AppColors.gestureOk
              : AppColors.textSecondary,
        ),
        _left(l10n, row),
        _payments(context, l10n, row),
        _balance(l10n, row),
      ],
      stacked: (context, row) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Expanded(child: _month(context, l10n, row, pill: true)),
              _left(l10n, row, named: true),
            ],
          ),
          _due(row, wide: true),
          _payments(context, l10n, row),
        ],
      ),
    );
  }

  static String _money(PayrollStatementRow row, int cents) =>
      PayrollLabels.money(cents, row.currency);

  static Widget _amount(String text, Color? color) => Text(
    text,
    textAlign: TextAlign.end,
    style: PayrollListTable.amount(color),
  );

  Widget _month(
    BuildContext context,
    AppLocalizations l10n,
    PayrollStatementRow row, {
    bool pill = false,
  }) {
    final standing = row.standing;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          PayrollDebtLabels.monthTitle(context, row.month.month),
          style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
        ),
        if (standing == null)
          PayrollTag(
            l10n.payrollRecordOngoing,
            Icons.edit_outlined,
            AppColors.gestureNeutral,
            AppColors.gestureNeutralSoft,
          ).pill()
        else if (pill)
          PayrollSettlementPill(status: standing),
      ],
    );
  }

  /// La part reçue sur la part restante ; un mois en cours reste gris.
  Widget _due(PayrollStatementRow row, {bool wide = false}) {
    final locked = row.standing != null;
    final due = row.dueInCents;
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: wide ? double.infinity : AppDimensions.payrollGaugeMax,
            ),
            child: PayrollGauge(
              value: due <= 0 ? 0 : row.receivedInCents / due,
              color: AppColors.vertSavane,
              track: locked && row.leftInCents > 0
                  ? AppColors.gestureDangerSoft
                  : AppColors.surfaceAlt,
            ),
          ),
        ),
        Text(_money(row, due), style: PayrollListTable.amount()),
      ],
    );
  }

  Widget _left(
    AppLocalizations l10n,
    PayrollStatementRow row, {
    bool named = false,
  }) {
    if (row.standing == PayrollSettlementStatus.nothingToPay) {
      return _amount(l10n.payrollSettlementNothing, AppColors.textSecondary);
    }
    if (row.leftInCents <= 0) {
      return _amount(l10n.payrollSettlementSettled, AppColors.gestureOk);
    }
    final money = _money(row, row.leftInCents);
    return _amount(
      named ? l10n.payrollManualLeft(money) : money,
      row.standing == null ? AppColors.textSecondary : AppColors.error,
    );
  }

  Widget _payments(
    BuildContext context,
    AppLocalizations l10n,
    PayrollStatementRow row,
  ) => row.payments.isEmpty
      ? Text(
          row.dueInCents <= 0 ? l10n.payrollNoValue : l10n.payrollRecordNotPaid,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        )
      : Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final payment in row.payments)
              PayrollTag(
                PayrollLabels.dated(context, payment.paidAt),
                Icons.payments_outlined,
                AppColors.gestureOk,
                AppColors.gestureOkSoft,
              ).pill(maxLines: 2),
          ],
        );

  Widget _balance(AppLocalizations l10n, PayrollStatementRow row) =>
      switch (row.cumulatedInCents) {
        null => _amount('—', AppColors.textSecondary),
        0 => _amount(l10n.payrollRecordUpToDate, AppColors.gestureOk),
        final cents => _amount(_money(row, cents), AppColors.error),
      };
}
