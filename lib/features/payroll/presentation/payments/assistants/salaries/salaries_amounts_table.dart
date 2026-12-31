import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_share.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_salaries_plan.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_field.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_mode_menu.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_agent_name.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Chaque agent : son montant ou sa part, corrigés à la main, ce qui devient
/// arriéré, et son mode.
class SalariesAmountsTable extends StatelessWidget {
  final List<PayrollSalaryRow> rows;
  final PayrollSalariesChoices choices;
  final PayrollSnapshot snapshot;
  final ValueChanged<PayrollSalariesChoices> onChanged;

  const SalariesAmountsTable({
    super.key,
    required this.rows,
    required this.choices,
    required this.snapshot,
    required this.onChanged,
  });

  static String symbolOf(String currency) => MoneyFormat.symbolOf(currency);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < AppBreakpoints.dataTableCardsMax
          ? _cards(l10n)
          : _table(l10n),
    );
  }

  String _nameOf(PayrollSalaryRow row) =>
      snapshot.member(row.staffMemberId)?.fullName ?? row.staffMemberId;

  Widget _name(PayrollSalaryRow row) => PaymentAgentName(
    member: snapshot.member(row.staffMemberId),
    staffMemberId: row.staffMemberId,
  );

  Widget _amount(AppLocalizations l10n, PayrollSalaryRow row) => WizardField(
    text: AmountInput.fromCents(row.amountInCents),
    suffix: symbolOf(choices.currency),
    semanticsLabel: l10n.payrollWizardAmountOf(_nameOf(row)),
    onChanged: (text) =>
        onChanged(choices.adjust(row, AmountInput.toCentsOrZero(text) ?? 0)),
  );

  Widget _share(AppLocalizations l10n, PayrollSalaryRow row) => WizardField(
    text: '${row.sharePercent}',
    suffix: '%',
    semanticsLabel: l10n.payrollWizardShareOf(_nameOf(row)),
    width: AppDimensions.payWizardShare,
    onChanged: (text) {
      final share = int.tryParse(text.trim());
      if (share == null || share > PayrollPaymentShare.maxPercent) return;
      onChanged(
        choices.adjust(
          row,
          PayrollPaymentShare.amountOf(
            availableInCents: row.dueInCents,
            sharePercent: share,
            roundingStepInCents: choices.roundingStepInCents,
          ),
        ),
      );
    },
  );

  Widget _left(AppLocalizations l10n, PayrollSalaryRow row) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(
        row.leftInCents == 0
            ? l10n.payrollPaymentsSettled
            : PayrollPaymentLabels.money(row.leftInCents, choices.currency),
        textAlign: TextAlign.end,
        style: EteeloColumnTableRow.figures(
          color: row.leftInCents == 0
              ? AppColors.gestureOk
              : AppColors.gestureWarn,
          strong: true,
        ),
      ),
      if (row.adjusted)
        InkWell(
          onTap: () => onChanged(choices.adjust(row, null)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Text(
              l10n.payrollWizardRevert(choices.sharePercent),
              textAlign: TextAlign.end,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.bleuArdoise,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
    ],
  );

  Widget _mode(PayrollSalaryRow row) => WizardModeMenu(
    mode: row.mode,
    name: _nameOf(row),
    onChanged: (mode) => onChanged(choices.payBy(row.staffMemberId, mode)),
  );

  Widget _table(AppLocalizations l10n) {
    const widths = <double?>[
      null,
      AppDimensions.payColFigure,
      AppDimensions.payWizardField,
      AppDimensions.payWizardShare,
      AppDimensions.payColFigure,
      AppDimensions.payColMode,
    ];
    return EteeloColumnTable(
      minWidth: AppBreakpoints.sideBySideMin,
      widths: widths,
      frozenFirstColumn: true,
      tone: ListingTones.financeTable,
      endAligned: const {1, 2, 3, 4},
      headers: [
        l10n.payrollPaymentsColAgent,
        l10n.payrollWizardTileNet,
        l10n.payrollPaymentsColToPay,
        l10n.payrollPaymentsColShare,
        l10n.payrollPaymentsTileLeft,
        l10n.payrollPaymentsColMode,
      ],
      rowCount: rows.length,
      row: (context, index) {
        final row = rows[index];
        return EteeloColumnTableRow(
          key: ValueKey(row.staffMemberId),
          widths: widths,
          cells: [
            _name(row),
            Text(
              PayrollPaymentLabels.money(row.dueInCents, choices.currency),
              textAlign: TextAlign.end,
              style: EteeloColumnTableRow.figures(),
            ),
            _amount(l10n, row),
            _share(l10n, row),
            _left(l10n, row),
            _mode(row),
          ],
        );
      },
    );
  }

  Widget _cards(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      for (final row in rows)
        KubaPopinCard(
          key: ValueKey(row.staffMemberId),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Row(
                children: [
                  Expanded(child: _name(row)),
                  Text(
                    PayrollPaymentLabels.money(
                      row.dueInCents,
                      choices.currency,
                    ),
                    style: EteeloColumnTableRow.figures(),
                  ),
                ],
              ),
              Row(
                spacing: AppSpacing.sm,
                children: [
                  Expanded(child: _amount(l10n, row)),
                  _share(l10n, row),
                ],
              ),
              Row(
                children: [
                  Expanded(child: _mode(row)),
                  _left(l10n, row),
                ],
              ),
            ],
          ),
        ),
    ],
  );
}
