import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_config_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_section_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un champ répété pour chaque devise que l'école a réglée ; son nom porte la
/// devise dès qu'il y en a deux.
List<Widget> payrollConfigPerCurrency(
  BuildContext context,
  PayrollConfigForm form, {
  required String Function(String currency) field,
  required String label,
  required String Function(String symbol) unit,
  required String hint,
}) {
  final l10n = AppLocalizations.of(context)!;
  final currencies = form.draft.currencies;
  return [
    for (final currency in currencies)
      PayrollConfigInput(
        form: form,
        field: field(currency),
        label: currencies.length == 1
            ? label
            : l10n.payrollCfgInCurrency(label, MoneyFormat.symbolOf(currency)),
        unit: unit(MoneyFormat.symbolOf(currency)),
        hint: hint,
      ),
  ];
}

/// IPR : retenu ou non, et son forfait par devise. Le taux n'est pas offert
/// (contrat §11).
class PayrollConfigIpr extends StatelessWidget {
  final PayrollConfigForm form;

  const PayrollConfigIpr({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PayrollConfigSectionCard(
      section: PayrollSettingsSection.ipr,
      form: form,
      children: [
        PayrollConfigSwitch(
          form: form,
          field: 'legalDeductionsEnabled',
          hint: l10n.payrollCfgLegalHint,
          value: form.draft.edited.legalDeductionsEnabled,
          onChanged: (value) =>
              form.draft.edit((s) => s.copyWith(legalDeductionsEnabled: value)),
        ),
        PayrollConfigFields(
          children: payrollConfigPerCurrency(
            context,
            form,
            field: (c) =>
                PayrollSettingsDiff.currencyField(c, 'iprFlatInCents'),
            label: l10n.payrollCfgIprFlat,
            unit: l10n.payrollCfgUnitPerAgent,
            hint: l10n.payrollCfgIprFlatHint,
          ),
        ),
      ],
    );
  }
}

/// CNSS & charges : la part de l'agent par devise, puis ce que l'école paie en
/// plus.
class PayrollConfigCnss extends StatelessWidget {
  final PayrollConfigForm form;

  const PayrollConfigCnss({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget employer(String field, String hint) => PayrollConfigInput(
      form: form,
      field: field,
      label: PayrollConfigTexts.field(l10n, field),
      unit: l10n.payrollCfgUnitPercent,
      hint: hint,
    );
    return PayrollConfigSectionCard(
      section: PayrollSettingsSection.cnss,
      form: form,
      children: [
        PayrollConfigFields(
          children: [
            ...payrollConfigPerCurrency(
              context,
              form,
              field: (c) =>
                  PayrollSettingsDiff.currencyField(c, 'cnssPermille'),
              label: l10n.payrollCfgCnssEmployee,
              unit: (_) => l10n.payrollCfgUnitOfBase,
              hint: l10n.payrollCfgCnssEmployeeHint,
            ),
            if (form.draft.showsWide) ...[
              employer('cnssEmployerPermille', l10n.payrollCfgCnssEmployerHint),
              employer('inppPermille', l10n.payrollCfgInppHint),
              employer('onemPermille', l10n.payrollCfgOnemHint),
            ],
          ],
        ),
      ],
    );
  }
}
