import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';

/// Le bloc `payments` des réglages de paie (contrat §6) sur le fil.
///
/// Un champ absent ou illisible prend son défaut : celui qui ouvre le moins.
abstract final class PayrollPaymentSettingsJson {
  static PayrollPaymentSettings parse(Map<dynamic, dynamic>? raw) {
    const defaults = PayrollPaymentSettings.defaults;
    if (raw == null) return defaults;
    final natures = [
      for (final wire in raw.texts('manualArrearNatures'))
        if (ManualArrearNature.fromWire(wire) case final nature
            when nature != ManualArrearNature.unknown)
          nature,
    ];
    return PayrollPaymentSettings(
      isServed: true,
      defaultSharePercent: _within(
        raw.integer('defaultSharePercent'),
        10,
        100,
        defaults.defaultSharePercent,
      ),
      defaultRoundingSteps: {
        ...defaults.defaultRoundingSteps,
        ..._byCurrency(raw['defaultRoundingSteps'], 'stepInCents'),
      },
      declarationEnabled: raw.flag('declarationEnabled') ?? false,
      declarationLimits: _byCurrency(raw['declarationLimits'], 'limitInCents'),
      declarationProofRequired: raw.flag('declarationProofRequired') ?? false,
      approvalMethods: _choices(raw['approvalMethods']),
      flagReasons: _choices(raw['flagReasons']),
      circuitRequired: raw.flag('circuitRequired') ?? false,
      arrearsOrder: PayrollArrearsOrder.fromWire(raw.text('arrearsOrder')),
      manualArrearNatures: natures.isEmpty
          ? defaults.manualArrearNatures
          : natures,
      manualArrearMaxMonths: _within(
        raw.integer('manualArrearMaxMonths'),
        1,
        60,
        defaults.manualArrearMaxMonths,
      ),
      manualArrearDeclarationLimits: _byCurrency(
        raw['manualArrearDeclarationLimits'],
        'limitInCents',
      ),
      openingBalanceProofRequired:
          raw.flag('openingBalanceProofRequired') ?? false,
      payslipPlace: raw.text('payslipPlace'),
    );
  }

  static Map<String, dynamic> encode(PayrollPaymentSettings settings) => {
    'defaultSharePercent': settings.defaultSharePercent,
    'defaultRoundingSteps': _amounts(
      settings.defaultRoundingSteps,
      'stepInCents',
    ),
    'declarationEnabled': settings.declarationEnabled,
    'declarationLimits': _amounts(settings.declarationLimits, 'limitInCents'),
    'declarationProofRequired': settings.declarationProofRequired,
    'approvalMethods': _encodeChoices(settings.approvalMethods),
    'flagReasons': _encodeChoices(settings.flagReasons),
    'circuitRequired': settings.circuitRequired,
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
  };

  /// `[{ currency, stepInCents | limitInCents }]` ; une devise absente n'a pas
  /// de plafond. Le bloc part toujours entier : la taire, c'est le retirer.
  static List<Map<String, dynamic>> _amounts(
    Map<String, int> byCurrency,
    String field,
  ) => [
    for (final entry in byCurrency.entries)
      {'currency': entry.key, field: entry.value},
  ];

  static Map<String, int> _byCurrency(Object? raw, String field) => {
    if (raw is List)
      for (final item in raw)
        if (item is Map)
          if ((item.text('currency'), item.integer(field)) case (
            final String code,
            final int value,
          ) when value > 0)
            CurrencyCode.normalize(code): value,
  };

  static List<PayrollChoice> _choices(Object? raw) => [
    if (raw is List)
      for (final item in raw)
        if (item is Map)
          if ((item.text('code'), item.text('label')) case (
            final String code,
            final String label,
          ))
            PayrollChoice(
              code: code,
              label: label,
              archived: item.flag('archived') ?? false,
            ),
  ];

  static List<Map<String, dynamic>> _encodeChoices(
    List<PayrollChoice> choices,
  ) => [
    for (final choice in choices)
      {'code': choice.code, 'label': choice.label, 'archived': choice.archived},
  ];

  static int _within(int? value, int min, int max, int fallback) =>
      value != null && value >= min && value <= max ? value : fallback;
}
