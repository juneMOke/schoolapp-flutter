import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_section_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/sections/payroll_config_legal.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_tone.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Retenues internes & compléments : la PC/E, les heures sup. et les
/// allocations. Les rubriques propres à l'école suivent dans leur carte.
class PayrollConfigInternal extends StatelessWidget {
  final PayrollConfigForm form;

  const PayrollConfigInternal({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = form.draft;
    return PayrollConfigSectionCard(
      section: PayrollSettingsSection.internal,
      form: form,
      children: [
        if (draft.showsWide)
          PayrollConfigSwitch(
            form: form,
            field: 'childcareEnabled',
            hint: l10n.payrollCfgChildcareHint,
            value: draft.edited.childcareEnabled,
            onChanged: (value) =>
                draft.edit((s) => s.copyWith(childcareEnabled: value)),
          ),
        PayrollConfigFields(
          children: [
            PayrollConfigInput(
              form: form,
              field: 'overtimeMultiplierPermille',
              label: l10n.payrollCfgOvertime,
              unit: l10n.payrollCfgUnitHourly,
              hint: l10n.payrollCfgOvertimeHint(
                '${draft.effective.monthlyHoursDivisor}',
              ),
            ),
            PayrollConfigInput(
              form: form,
              field: 'monthlyHoursDivisor',
              label: l10n.payrollCfgMonthHours,
              unit: l10n.payrollCfgUnitHours,
              hint: l10n.payrollCfgMonthHoursHint,
            ),
            for (final (name, label, unit, hint) in [
              (
                'defaultOvertimeRateInCents',
                l10n.payrollCfgRate,
                l10n.payrollCfgUnitPerHour,
                l10n.payrollCfgRateHint,
              ),
              (
                'overtimeRateStepInCents',
                l10n.payrollCfgStep,
                (String symbol) => symbol,
                l10n.payrollCfgStepHint,
              ),
              (
                'childAllowanceInCents',
                l10n.payrollCfgAllowance,
                l10n.payrollCfgUnitPerChild,
                l10n.payrollCfgAllowanceHint,
              ),
            ])
              ...payrollConfigPerCurrency(
                context,
                form,
                field: (c) => PayrollSettingsDiff.currencyField(c, name),
                label: label,
                unit: unit,
                hint: hint,
              ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            PayrollConfigLabel(
              l10n.payrollCfgKinds,
              modified: draft.touched.contains('allowanceEligibleKinds'),
            ),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final kind in StaffContractKind.values)
                  EteeloFilterChip(
                    label: StaffLabels.contract(l10n, kind),
                    selected: draft.edited.allowanceEligibleKinds.contains(
                      kind,
                    ),
                    color: StaffContractTone.of(kind).color,
                    soft: StaffContractTone.of(kind).soft,
                    ink: StaffContractTone.of(kind).ink,
                    onTap: form.readOnly ? null : () => draft.toggleKind(kind),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
