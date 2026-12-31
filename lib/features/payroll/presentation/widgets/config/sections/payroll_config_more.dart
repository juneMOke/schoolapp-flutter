import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_config_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_section_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Avances & prêts : ce que l'école accorde encore, et jusqu'où.
class PayrollConfigAdvances extends StatelessWidget {
  final PayrollConfigForm form;

  const PayrollConfigAdvances({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = form.draft;
    return PayrollConfigSectionCard(
      section: PayrollSettingsSection.advances,
      form: form,
      children: [
        PayrollConfigSwitch(
          form: form,
          field: 'salaryAdvancesEnabled',
          hint: l10n.payrollCfgAdvancesToggleHint,
          value: draft.edited.salaryAdvancesEnabled,
          onChanged: (value) =>
              draft.edit((s) => s.copyWith(salaryAdvancesEnabled: value)),
        ),
        PayrollConfigSwitch(
          form: form,
          field: 'staffLoansEnabled',
          hint: l10n.payrollCfgLoansToggleHint,
          value: draft.edited.staffLoansEnabled,
          onChanged: (value) =>
              draft.edit((s) => s.copyWith(staffLoansEnabled: value)),
        ),
        if (draft.showsWide)
          PayrollConfigFields(
            children: [
              PayrollConfigInput(
                form: form,
                field: 'advanceMaxPercent',
                label: l10n.payrollCfgAdvanceMax,
                unit: l10n.payrollCfgUnitOfBase,
                hint: l10n.payrollCfgAdvanceMaxHint,
              ),
              PayrollConfigInput(
                form: form,
                field: 'loanMaxMonths',
                label: l10n.payrollCfgLoanMonths,
                unit: l10n.payrollCfgUnitMonths,
                hint: l10n.payrollCfgLoanMonthsHint,
              ),
            ],
          ),
      ],
    );
  }
}

/// Bulletin de paie : le lieu et les trois intitulés de signature.
class PayrollConfigPayslip extends StatelessWidget {
  final PayrollConfigForm form;

  const PayrollConfigPayslip({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget text(String field, String hint) => PayrollConfigInput(
      form: form,
      field: field,
      label: PayrollConfigTexts.field(l10n, field),
      hint: hint,
    );
    return PayrollConfigSectionCard(
      section: PayrollSettingsSection.payslip,
      form: form,
      children: [
        PayrollConfigFields(
          children: [
            if (form.draft.showsPayments)
              text(
                PayrollSettingsDiff.paymentField('payslipPlace'),
                l10n.payrollCfgPlaceHint,
              ),
            if (form.draft.showsWide)
              for (final field in const [
                'signatureBeneficiaryLabel',
                'signatureDirectorLabel',
                'signatureCashierLabel',
              ])
                text(field, l10n.payrollCfgSignatureHint),
          ],
        ),
      ],
    );
  }
}
