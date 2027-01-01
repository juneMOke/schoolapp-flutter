import 'dart:convert';

import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/settings/payroll_settings_version.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

/// Les rubriques de la Configuration, dans l'ordre du menu.
enum PayrollSettingsSection {
  attendance,
  ipr,
  cnss,
  internal,
  payments,
  arrears,
  advances,
  payslip,
  history,
}

/// Les réglages à plat, sous les noms du serveur : l'écart montré avant
/// d'enregistrer se lit comme celui de l'historique.
abstract final class PayrollSettingsDiff {
  static String currencyField(String currency, String name) =>
      'currencyRules.$currency.$name';

  static String paymentField(String name) => 'payments.$name';

  static Map<String, Object?> flatten(PayrollSettings settings) => {
    'monthlyHoursDivisor': settings.monthlyHoursDivisor,
    'overtimeMultiplierPermille': settings.overtimeMultiplierPermille,
    'absenceDeductionEnabled': settings.absenceDeductionEnabled,
    'allowanceEligibleKinds': [
      for (final kind in StaffContractKind.values)
        if (settings.allowanceEligibleKinds.contains(kind)) kind.wire,
    ],
    'legalDeductionsEnabled': settings.legalDeductionsEnabled,
    'salaryAdvancesEnabled': settings.salaryAdvancesEnabled,
    'staffLoansEnabled': settings.staffLoansEnabled,
    for (final MapEntry(key: currency, value: rule)
        in settings.byCurrency.entries) ...{
      currencyField(currency, 'childAllowanceInCents'):
          rule.childAllowanceInCents,
      currencyField(currency, 'defaultOvertimeRateInCents'):
          rule.defaultOvertimeRateInCents,
      currencyField(currency, 'overtimeRateStepInCents'):
          rule.overtimeRateStepInCents,
      currencyField(currency, 'iprFlatInCents'): rule.iprFlatInCents,
      currencyField(currency, 'cnssPermille'): rule.cnssPermille,
    },
    if (settings.wideSettingsServed) ...{
      'cnssEmployerPermille': settings.cnssEmployerPermille,
      'inppPermille': settings.inppPermille,
      'onemPermille': settings.onemPermille,
      'advanceMaxPercent': settings.advanceMaxPercent,
      'loanMaxMonths': settings.loanMaxMonths,
      'childcareEnabled': settings.childcareEnabled,
      'signatureBeneficiaryLabel': settings.signatureBeneficiaryLabel,
      'signatureDirectorLabel': settings.signatureDirectorLabel,
      'signatureCashierLabel': settings.signatureCashierLabel,
    },
    if (settings.payments.isServed) ..._payments(settings.payments),
  };

  static Map<String, Object?> _payments(PayrollPaymentSettings settings) => {
    for (final MapEntry(key: name, value: value) in {
      'defaultSharePercent': settings.defaultSharePercent,
      'defaultRoundingSteps': _amounts(
        settings.defaultRoundingSteps,
        'stepInCents',
      ),
      'circuitRequired': settings.circuitRequired,
      'declarationEnabled': settings.declarationEnabled,
      'declarationLimits': _amounts(settings.declarationLimits, 'limitInCents'),
      'declarationProofRequired': settings.declarationProofRequired,
      'approvalMethods': _choices(settings.approvalMethods),
      'flagReasons': _choices(settings.flagReasons),
      'arrearsOrder': settings.arrearsOrder.wire,
      'manualArrearNatures': [
        for (final nature in settings.manualArrearNatures) nature.wire,
      ],
      'manualArrearMaxMonths': settings.manualArrearMaxMonths,
      'manualArrearDeclarationLimits': _amounts(
        settings.manualArrearDeclarationLimits,
        'limitInCents',
      ),
      'openingBalanceProofRequired': settings.openingBalanceProofRequired,
      'payslipPlace': settings.payslipPlace,
    }.entries)
      paymentField(name): value,
  };

  static List<Map<String, Object?>> _amounts(
    Map<String, int> byCurrency,
    String key,
  ) => [
    for (final currency in byCurrency.keys.toList()..sort())
      {'currency': currency, key: byCurrency[currency]},
  ];

  static List<Map<String, Object?>> _choices(List<PayrollChoice> choices) => [
    for (final choice in choices)
      {'code': choice.code, 'label': choice.label, 'archived': choice.archived},
  ];

  /// Ce qui sépare [before] de [after], dans l'ordre des rubriques.
  static List<PayrollSettingChange> changes(
    PayrollSettings before,
    PayrollSettings after,
  ) {
    final old = flatten(before);
    final next = flatten(after);
    final changes = [
      for (final field in {...next.keys, ...old.keys})
        if (jsonEncode(old[field]) != jsonEncode(next[field]))
          PayrollSettingChange(
            field: field,
            before: old[field],
            after: next[field],
          ),
    ];
    return [
      for (final section in PayrollSettingsSection.values)
        for (final change in changes)
          if (sectionOf(change.field) == section) change,
    ];
  }

  /// [after] laisse-t-il déclarer n'importe quel montant dans une devise, alors
  /// que [before] ne le permettait pas ? L'écran demande alors une
  /// confirmation (contrat §6) ; le serveur, lui, l'accepte.
  static bool opensUnlimitedDeclaration(
    PayrollSettings before,
    PayrollSettings after,
  ) => after.byCurrency.keys.any(
    (currency) =>
        _unlimited(after.payments, currency) &&
        !_unlimited(before.payments, currency),
  );

  static bool _unlimited(PayrollPaymentSettings payments, String currency) =>
      payments.declarationEnabled &&
      payments.declarationLimitOf(currency) == null;

  static PayrollSettingsSection sectionOf(String field) => switch (field) {
    'absenceDeductionEnabled' => PayrollSettingsSection.attendance,
    'legalDeductionsEnabled' => PayrollSettingsSection.ipr,
    'cnssEmployerPermille' ||
    'inppPermille' ||
    'onemPermille' => PayrollSettingsSection.cnss,
    'advanceMaxPercent' ||
    'loanMaxMonths' ||
    'salaryAdvancesEnabled' ||
    'staffLoansEnabled' => PayrollSettingsSection.advances,
    'signatureBeneficiaryLabel' ||
    'signatureDirectorLabel' ||
    'signatureCashierLabel' ||
    'payments.payslipPlace' => PayrollSettingsSection.payslip,
    'payments.arrearsOrder' ||
    'payments.manualArrearNatures' ||
    'payments.manualArrearMaxMonths' ||
    'payments.manualArrearDeclarationLimits' ||
    'payments.openingBalanceProofRequired' => PayrollSettingsSection.arrears,
    _ when field.startsWith('payments.') => PayrollSettingsSection.payments,
    _ when field.endsWith('.iprFlatInCents') => PayrollSettingsSection.ipr,
    _ when field.endsWith('.cnssPermille') => PayrollSettingsSection.cnss,
    _ => PayrollSettingsSection.internal,
  };
}
