import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_config_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_choice.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_field.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_section_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/sections/payroll_config_legal.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Arriérés : dans quel ordre on règle, et ce qu'un arriéré créé à la main a
/// le droit d'être.
class PayrollConfigArrears extends StatelessWidget {
  final PayrollConfigForm form;

  const PayrollConfigArrears({super.key, required this.form});

  static String _name(String name) => PayrollSettingsDiff.paymentField(name);

  static IconData _icon(ManualArrearNature nature) => switch (nature) {
    ManualArrearNature.openingBalance => Icons.history_rounded,
    ManualArrearNature.regularization => Icons.sync_rounded,
    _ => Icons.description_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = form.draft;
    final payments = draft.edited.payments;
    final touched = draft.touched;
    return PayrollConfigSectionCard(
      section: PayrollSettingsSection.arrears,
      form: form,
      children: [
        _group(
          l10n.payrollCfgOrder,
          modified: touched.contains(_name('arrearsOrder')),
          children: [
            for (final order in PayrollArrearsOrder.values)
              PayrollConfigChoice(
                title: PayrollConfigTexts.order(l10n, order),
                hint: order == PayrollArrearsOrder.priorityFirst
                    ? l10n.payrollCfgOrderPriorityHint
                    : l10n.payrollCfgOrderOldestHint,
                icon: order == PayrollArrearsOrder.priorityFirst
                    ? Icons.flag_outlined
                    : Icons.calendar_today_outlined,
                selected: payments.arrearsOrder == order,
                onTap: form.readOnly
                    ? null
                    : () => draft.editPayments(
                        (p) => p.copyWith(arrearsOrder: order),
                      ),
              ),
          ],
        ),
        _group(
          l10n.payrollCfgNatures,
          modified: touched.contains(_name('manualArrearNatures')),
          hint: l10n.payrollCfgNaturesHint,
          children: [
            for (final nature in ManualArrearNature.selectable)
              PayrollConfigChoice(
                title: PayrollDashboardLabels.nature(l10n, nature),
                icon: _icon(nature),
                multiple: true,
                selected: payments.manualArrearNatures.contains(nature),
                onTap: form.readOnly ? null : () => draft.toggleNature(nature),
              ),
          ],
        ),
        PayrollConfigFields(
          children: [
            PayrollConfigInput(
              form: form,
              field: _name('manualArrearMaxMonths'),
              label: l10n.payrollCfgMaxMonths,
              unit: l10n.payrollCfgUnitMonths,
              hint: l10n.payrollCfgMaxMonthsHint,
            ),
            ...payrollConfigPerCurrency(
              context,
              form,
              field: (c) => PayrollConfigNumbers.limitKey(
                'manualArrearDeclarationLimits',
                c,
              ),
              label: l10n.payrollCfgArrearLimit,
              unit: l10n.payrollCfgUnitNoLimit,
              hint: l10n.payrollCfgArrearLimitHint,
            ),
          ],
        ),
        PayrollConfigSwitch(
          form: form,
          field: _name('openingBalanceProofRequired'),
          hint: l10n.payrollCfgOpeningProofHint,
          value: payments.openingBalanceProofRequired,
          onChanged: (value) => draft.editPayments(
            (p) => p.copyWith(openingBalanceProofRequired: value),
          ),
        ),
      ],
    );
  }

  Widget _group(
    String title, {
    required bool modified,
    required List<Widget> children,
    String? hint,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      PayrollConfigLabel(title, modified: modified),
      PayrollConfigFields(children: children),
      if (hint != null) PayrollConfigHint(hint),
    ],
  );
}
