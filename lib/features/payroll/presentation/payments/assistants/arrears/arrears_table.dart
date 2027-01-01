import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_arrears_plan.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_field.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_mode_menu.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_agent_name.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les agents à qui l'école doit encore de l'argent : à cocher, avec le
/// montant de chacun.
class ArrearsTable extends StatelessWidget {
  final List<PayrollArrearsRow> rows;
  final PayrollArrearsPlan plan;
  final PayrollSnapshot snapshot;
  final ValueChanged<PayrollArrearsChoices> onChanged;

  const ArrearsTable({
    super.key,
    required this.rows,
    required this.plan,
    required this.snapshot,
    required this.onChanged,
  });

  PayrollArrearsChoices get _choices => plan.choices;

  Set<String> get _selection =>
      _choices.selection ??
      {for (final row in plan.rows) row.staffMemberId.toLowerCase()};

  void _check(PayrollArrearsRow row, bool checked) {
    final key = row.staffMemberId.toLowerCase();
    onChanged(
      _choices.copyWith(
        selection: () =>
            checked ? {..._selection, key} : ({..._selection}..remove(key)),
      ),
    );
  }

  String _money(int cents) =>
      PayrollPaymentLabels.money(cents, _choices.currency);

  String _nameOf(PayrollArrearsRow row) =>
      snapshot.member(row.staffMemberId)?.fullName ?? row.staffMemberId;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < AppBreakpoints.dataTableCardsMax
        ? _cards(context)
        : _table(context),
  );

  Widget _box(PayrollArrearsRow row) => SizedBox.square(
    dimension: AppDimensions.minTouchTarget,
    child: Checkbox(
      value: row.selected,
      semanticLabel: _nameOf(row),
      onChanged: (value) => _check(row, value ?? false),
    ),
  );

  Widget _name(PayrollArrearsRow row, {Widget? below}) => PaymentAgentName(
    member: snapshot.member(row.staffMemberId),
    staffMemberId: row.staffMemberId,
    below: below,
  );

  Widget _months(BuildContext context, PayrollArrearsRow row) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final item in row.items)
          EteeloTonePill(
            icon: item.prioritized
                ? Icons.priority_high_rounded
                : item.source == PayrollItemSource.manual
                ? Icons.edit_note_rounded
                : Icons.event_note_outlined,
            label: [
              PayrollPaymentLabels.month(context, item.month),
              _money(item.dueInCents),
              if (item.prioritized) l10n.payrollWizardPriority,
            ].join(' · '),
            ink: item.prioritized ? AppColors.error : AppColors.gestureWarn,
            soft: item.prioritized
                ? AppColors.gestureDangerSoft
                : AppColors.gestureWarnSoft,
          ),
      ],
    );
  }

  Widget _amount(AppLocalizations l10n, PayrollArrearsRow row) => WizardField(
    text: AmountInput.fromCents(row.selected ? row.amountInCents : 0),
    suffix: MoneyFormat.symbolOf(_choices.currency),
    semanticsLabel: l10n.payrollWizardAmountOf(_nameOf(row)),
    enabled: row.selected,
    onChanged: (text) => onChanged(
      _choices.copyWith(
        amounts: {
          ..._choices.amounts,
          row.staffMemberId.toLowerCase():
              (AmountInput.toCentsOrZero(text) ?? 0).clamp(0, row.dueInCents),
        },
      ),
    ),
  );

  Widget _mode(PayrollArrearsRow row) => WizardModeMenu(
    mode: row.mode,
    name: _nameOf(row),
    onChanged: (mode) => onChanged(
      _choices.copyWith(
        modes: {..._choices.modes, row.staffMemberId.toLowerCase(): mode},
      ),
    ),
  );

  Widget _left(AppLocalizations l10n, PayrollArrearsRow row) => Text(
    row.leftInCents == 0
        ? l10n.payrollPaymentsSettled
        : _money(row.leftInCents),
    textAlign: TextAlign.end,
    style: EteeloColumnTableRow.figures(
      color: row.leftInCents == 0 ? AppColors.gestureOk : AppColors.gestureWarn,
      strong: true,
    ),
  );

  Widget _table(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const widths = <double?>[
      null,
      null,
      AppDimensions.payColFigure,
      AppDimensions.payWizardField,
      AppDimensions.payWizardField,
      AppDimensions.payColMode,
    ];
    return EteeloColumnTable(
      minWidth: AppBreakpoints.sideBySideMin,
      widths: widths,
      frozenFirstColumn: true,
      tone: ListingTones.financeTable,
      endAligned: const {2, 3, 4},
      headers: [
        l10n.payrollPaymentsColAgent,
        l10n.payrollWizardColMonths,
        l10n.payrollPaymentsColDue,
        l10n.payrollPaymentsColToPay,
        l10n.payrollWizardColRemains,
        l10n.payrollPaymentsColMode,
      ],
      rowCount: rows.length,
      row: (context, index) {
        final row = rows[index];
        return EteeloColumnTableRow(
          key: ValueKey(row.staffMemberId),
          widths: widths,
          cells: [
            Row(
              children: [
                _box(row),
                Expanded(child: _name(row)),
              ],
            ),
            _months(context, row),
            Text(
              _money(row.dueInCents),
              textAlign: TextAlign.end,
              style: EteeloColumnTableRow.figures(color: AppColors.error),
            ),
            _amount(l10n, row),
            _left(l10n, row),
            _mode(row),
          ],
        );
      },
    );
  }

  Widget _cards(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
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
                    _box(row),
                    Expanded(child: _name(row)),
                  ],
                ),
                _months(context, row),
                Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Expanded(child: _amount(l10n, row)),
                    Expanded(child: _left(l10n, row)),
                  ],
                ),
                _mode(row),
              ],
            ),
          ),
      ],
    );
  }
}
