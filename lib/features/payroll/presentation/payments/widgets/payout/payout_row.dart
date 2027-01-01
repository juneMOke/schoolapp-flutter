import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payout_plan.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_choice_chips.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_payout_fields.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_payout_proof.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un agent à payer : sa case (« A signé », « Payé »), son montant, sa
/// référence, et son mode, qui se change ici.
class PayoutRow extends StatefulWidget {
  final PayrollPayoutPlan plan;
  final PayrollPayoutRow row;
  final String name;
  final String currency;
  final ValueChanged<PayrollPayoutRow> onChanged;

  const PayoutRow({
    super.key,
    required this.plan,
    required this.row,
    required this.name,
    required this.currency,
    required this.onChanged,
  });

  @override
  State<PayoutRow> createState() => _PayoutRowState();
}

class _PayoutRowState extends State<PayoutRow> {
  late final _fields = PayrollPayoutControllers(
    phone: widget.row.phone,
    bankName: widget.row.bankName,
    bankAccount: widget.row.bankAccount,
  )..reference.text = widget.row.reference;
  bool _editing = false;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _typed() => widget.onChanged(
    widget.row.copyWith(
      phone: _fields.phone.text,
      bankName: _fields.bankName.text,
      bankAccount: _fields.bankAccount.text,
      reference: _fields.reference.text,
    ),
  );

  String _details(AppLocalizations l10n) {
    final row = widget.row;
    return switch (row.mode) {
      PayoutMode.cash => PayrollLabels.mode(l10n, row.mode),
      PayoutMode.mobileMoney => [
        if (row.operator case final operator?)
          PayrollLabels.operator(l10n, operator),
        row.phone,
      ].where((part) => part.isNotEmpty).join(' · '),
      PayoutMode.bank => [
        row.bankName,
        row.bankAccount,
      ].where((part) => part.isNotEmpty).join(' · '),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final row = widget.row;
    final cash = row.mode == PayoutMode.cash;
    final missing = widget.plan.isIncomplete(row);
    final rule = row.checked ? widget.plan.ruleOf(row) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: AppDimensions.minTouchTarget,
                child: Checkbox(
                  value: row.checked,
                  activeColor: AppColors.vertSavane,
                  semanticLabel:
                      '${widget.name} · '
                      '${cash ? l10n.payrollPaymentsPaySigned : l10n.payrollPaymentsPayDone}',
                  onChanged: missing
                      ? null
                      : (value) => widget.onChanged(
                          row.copyWith(checked: value ?? false),
                        ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: _who(l10n, missing: missing)),
              const SizedBox(width: AppSpacing.sm),
              Text(
                PayrollPaymentLabels.money(row.amountInCents, widget.currency),
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                constraints: const BoxConstraints.tightFor(
                  width: AppDimensions.minTouchTarget,
                  height: AppDimensions.minTouchTarget,
                ),
                tooltip: _editing
                    ? l10n.payrollPaymentsPayEditDone
                    : l10n.payrollPaymentsPayEditMode(widget.name),
                icon: Icon(
                  _editing ? Icons.expand_less_rounded : Icons.edit_outlined,
                  color: AppColors.bleuArdoise,
                ),
                onPressed: () => setState(() => _editing = !_editing),
              ),
            ],
          ),
          if (!cash && !widget.plan.isCommon(row.mode) && !missing)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppDimensions.minTouchTarget,
                top: AppSpacing.xs,
              ),
              child: EteeloTextInput(
                controller: _fields.reference,
                label: l10n.payrollPaymentsPayReference,
                capitalization: EteeloTextCapitalization.none,
                errorText: rule == PayrollPaymentRule.invalidReference
                    ? l10n.payrollPaymentsRuleReference
                    : null,
                onChanged: (_) => _typed(),
              ),
            ),
          EteeloDisclosure(
            open: _editing,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppDimensions.minTouchTarget,
                top: AppSpacing.sm,
              ),
              child: _editor(l10n),
            ),
          ),
        ],
      ),
    );
  }

  Widget _who(AppLocalizations l10n, {required bool missing}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        widget.name,
        style: AppTypography.labelLarge.copyWith(
          color: AppColors.financeInk,
          fontWeight: FontWeight.w600,
        ),
      ),
      Text(
        missing ? l10n.payrollPaymentsPayMissing : _details(l10n),
        style: AppTypography.bodySmall.copyWith(
          color: missing ? AppColors.gestureWarn : AppColors.textMutedAa,
          fontWeight: missing ? FontWeight.w600 : null,
        ),
      ),
    ],
  );

  Widget _editor(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PayrollChoiceChips<PayoutMode>(
        values: PayoutMode.values,
        selected: widget.row.mode,
        label: (mode) => PayrollLabels.mode(l10n, mode),
        icon: PayrollPayoutProof.iconOf,
        // Un autre mode, une autre preuve : la case se recoche.
        onSelected: (mode) =>
            widget.onChanged(widget.row.copyWith(mode: mode, checked: false)),
      ),
      PayrollPayoutFields(
        mode: widget.row.mode,
        operator: widget.row.operator,
        onOperator: (operator) =>
            widget.onChanged(widget.row.copyWith(operator: operator)),
        controllers: _fields,
        onChanged: _typed,
      ),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: KubaButton(
            label: l10n.payrollPaymentsPayEditDone,
            tone: KubaButtonTone.outline,
            height: AppDimensions.minTouchTarget,
            onPressed: () => setState(() => _editing = false),
          ),
        ),
      ),
    ],
  );
}
