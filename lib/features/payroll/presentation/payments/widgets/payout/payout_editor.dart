import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payout_plan.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/payout/payout_row.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_payout_proof.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les agents à payer, un onglet par mode : une signature chacun en espèces ;
/// ailleurs, une référence commune ou une par agent. Sert à enregistrer des
/// versements et à déclarer un paiement déjà fait.
class PayoutEditor extends StatefulWidget {
  final PayrollPayoutPlan plan;
  final String currency;
  final String Function(String staffMemberId) nameOf;
  final ValueChanged<PayrollPayoutPlan> onChanged;

  const PayoutEditor({
    super.key,
    required this.plan,
    required this.currency,
    required this.nameOf,
    required this.onChanged,
  });

  @override
  State<PayoutEditor> createState() => _PayoutEditorState();
}

class _PayoutEditorState extends State<PayoutEditor> {
  PayoutMode? _mode;
  final Map<PayoutMode, TextEditingController> _common = {
    for (final mode in PayoutMode.values) mode: TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    widget.plan.commonReferences.forEach((mode, text) {
      _common[mode]!.text = text;
    });
  }

  @override
  void dispose() {
    for (final controller in _common.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plan = widget.plan;
    final modes = plan.modes;
    if (modes.isEmpty) return const SizedBox.shrink();
    final mode = modes.contains(_mode) ? _mode! : modes.first;
    final rows = plan.of(mode);
    final cash = mode == PayoutMode.cash;
    final all = rows.every((row) => row.checked);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: HrSegments<PayoutMode>(
            semanticsLabel: l10n.payrollPaymentsColMode,
            selected: mode,
            onSelected: (mode) => setState(() => _mode = mode),
            options: [
              for (final value in modes)
                (
                  value: value,
                  label: PayrollLabels.mode(l10n, value),
                  dot: null,
                  count: plan.of(value).length,
                ),
            ],
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              PayrollPayoutProof.iconOf(mode),
              size: AppSpacing.xl,
              color: AppColors.bleuArdoise,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                cash
                    ? l10n.payrollPaymentsPayCashHelp
                    : l10n.payrollPaymentsPayRefHelp,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        if (!cash) _reference(l10n, mode),
        KubaPopinCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: KubaButton(
                  label: cash
                      ? l10n.payrollPaymentsPayAllSigned
                      : l10n.payrollPaymentsPayAllPaid,
                  icon: all
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  tone: KubaButtonTone.outline,
                  height: AppDimensions.minTouchTarget,
                  onPressed: () => widget.onChanged(plan.checkAll(mode, !all)),
                ),
              ),
              for (final row in rows) ...[
                const Divider(height: AppSpacing.sm, color: AppColors.border),
                PayoutRow(
                  key: ValueKey(row.staffMemberId),
                  plan: plan,
                  row: row,
                  name: widget.nameOf(row.staffMemberId),
                  currency: widget.currency,
                  onChanged: (row) => widget.onChanged(widget.plan.update(row)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _reference(AppLocalizations l10n, PayoutMode mode) {
    final plan = widget.plan;
    final common = plan.isCommon(mode);
    final wrong =
        common &&
        plan.checked.any(
          (row) =>
              row.mode == mode &&
              plan.ruleOf(row) == PayrollPaymentRule.invalidReference,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: HrSegments<bool>(
            semanticsLabel: l10n.payrollPaymentsPayReference,
            selected: common,
            onSelected: (value) => widget.onChanged(
              plan.withCommon(mode, value ? _common[mode]!.text : null),
            ),
            options: [
              (
                value: true,
                label: l10n.payrollPaymentsPayCommonRef,
                dot: null,
                count: null,
              ),
              (
                value: false,
                label: l10n.payrollPaymentsPayPerAgent,
                dot: null,
                count: null,
              ),
            ],
          ),
        ),
        if (common)
          EteeloTextInput(
            controller: _common[mode]!,
            label: l10n.payrollPaymentsPayCommonRef,
            capitalization: EteeloTextCapitalization.none,
            required: true,
            errorText: wrong ? l10n.payrollPaymentsRuleReference : null,
            onChanged: (text) => widget.onChanged(plan.withCommon(mode, text)),
          ),
      ],
    );
  }
}
