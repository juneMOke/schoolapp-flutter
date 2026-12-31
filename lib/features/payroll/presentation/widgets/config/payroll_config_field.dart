import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_settings_bounds.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';

/// Comment un nombre du barème s'écrit et se relit.
enum PayrollFieldUnit {
  /// Un entier (heures, mois, %).
  whole,

  /// Des millièmes, écrits en pour cent : 152 → « 15,2 ».
  permille,

  /// Des millièmes, écrits en coefficient : 1300 → « 1,3 ».
  factor,

  /// Un montant, en centimes de sa devise.
  money,
}

/// Un nombre du barème saisi au clavier : son nom sur le fil, ses bornes dans
/// l'unité rangée, et où il se lit et s'écrit dans les réglages.
class PayrollConfigNumber {
  final String field;
  final PayrollFieldUnit unit;
  final int min;
  final int max;

  /// La devise d'un montant.
  final String? currency;
  final int Function(PayrollSettings settings) read;
  final PayrollSettings Function(PayrollSettings settings, int value) write;

  const PayrollConfigNumber({
    required this.field,
    required this.unit,
    required this.min,
    required this.max,
    required this.read,
    required this.write,
    this.currency,
  });

  String format(int value) => switch (unit) {
    PayrollFieldUnit.whole => '$value',
    PayrollFieldUnit.permille => decimal(value, 10),
    PayrollFieldUnit.factor => decimal(value, 1000),
    PayrollFieldUnit.money => MoneyFormat.amountOnly(Money(value, currency!)),
  };

  /// La valeur rangée, ou `null` si le texte ne se lit pas. Un montant vidé
  /// vaut 0 ; tout autre champ vidé est une erreur.
  int? parse(String text) {
    final raw = text.trim();
    return switch (unit) {
      PayrollFieldUnit.whole => int.tryParse(raw),
      PayrollFieldUnit.permille => _scaled(raw, 10),
      PayrollFieldUnit.factor => _scaled(raw, 1000),
      PayrollFieldUnit.money =>
        raw.isEmpty ? 0 : AmountInput.toCentsOrZero(raw),
    };
  }

  bool isValid(int? value) => value != null && value >= min && value <= max;

  /// « 0,2 », « 13 » : sans zéro de trop.
  static String decimal(int value, int scale) {
    final digits = scale.toString().length - 1;
    final whole = value ~/ scale;
    final rest = (value % scale)
        .toString()
        .padLeft(digits, '0')
        .replaceFirst(RegExp(r'0+$'), '');
    return rest.isEmpty ? '$whole' : '$whole,$rest';
  }

  /// Un décimal à la virgule ou au point ; plus précis que l'unité rangée, il
  /// est refusé plutôt qu'arrondi en silence.
  static int? _scaled(String raw, int scale) {
    final digits = scale.toString().length - 1;
    final match = RegExp(
      '^(\\d{1,6})(?:[.,](\\d{1,$digits}))?\$',
    ).firstMatch(raw);
    if (match == null) return null;
    final rest = (match[2] ?? '').padRight(digits, '0');
    return int.parse(match[1]!) * scale + int.parse(rest);
  }
}

/// Le catalogue des nombres saisis.
abstract final class PayrollConfigNumbers {
  /// Un plafond ou un montant au-delà n'est plus une paie (10 milliards).
  static const int maxAmount = 1000000000000;

  /// L'IPR forfaitaire (spec R4 : 0 à 1 000 $ par agent et par mois) ; en
  /// francs, l'équivalent large.
  static int maxIpr(String currency) =>
      MoneyFormat.decimalsOf(currency) == 0 ? 500000000 : 100000;

  static List<PayrollConfigNumber> of(PayrollSettings settings) => [
    PayrollConfigNumber(
      field: 'monthlyHoursDivisor',
      unit: PayrollFieldUnit.whole,
      min: PayrollSettingsBounds.monthlyHours.min,
      max: PayrollSettingsBounds.monthlyHours.max,
      read: (s) => s.monthlyHoursDivisor,
      write: (s, v) => s.copyWith(monthlyHoursDivisor: v),
    ),
    PayrollConfigNumber(
      field: 'overtimeMultiplierPermille',
      unit: PayrollFieldUnit.factor,
      min: PayrollSettingsBounds.overtimeMultiplierPermille.min,
      max: PayrollSettingsBounds.overtimeMultiplierPermille.max,
      read: (s) => s.overtimeMultiplierPermille,
      write: (s, v) => s.copyWith(overtimeMultiplierPermille: v),
    ),
    for (final currency in settings.byCurrency.keys) ..._perCurrency(currency),
    if (settings.wideSettingsServed) ..._wide,
    if (settings.payments.isServed) ...[
      ..._payments,
      for (final currency in settings.byCurrency.keys) ...[
        _limit(
          'declarationLimits',
          currency,
          (p) => p.declarationLimits,
          (p, limits) => p.copyWith(declarationLimits: limits),
        ),
        _limit(
          'manualArrearDeclarationLimits',
          currency,
          (p) => p.manualArrearDeclarationLimits,
          (p, limits) => p.copyWith(manualArrearDeclarationLimits: limits),
        ),
      ],
    ],
  ];

  /// La clé d'un plafond : un champ du fil par liste, un champ de saisie par
  /// devise.
  static String limitKey(String name, String currency) =>
      '${PayrollSettingsDiff.paymentField(name)}#$currency';

  static List<PayrollConfigNumber> _perCurrency(String currency) {
    PayrollConfigNumber rule(
      String name, {
      required int Function(PayrollCurrencySettings rule) read,
      required PayrollCurrencySettings Function(
        PayrollCurrencySettings rule,
        int value,
      )
      write,
      int min = 0,
      int max = maxAmount,
      PayrollFieldUnit unit = PayrollFieldUnit.money,
    }) => PayrollConfigNumber(
      field: PayrollSettingsDiff.currencyField(currency, name),
      unit: unit,
      min: min,
      max: max,
      currency: currency,
      read: (s) => read(s.of(currency)),
      write: (s, v) => s.copyWith(
        byCurrency: {...s.byCurrency, currency: write(s.of(currency), v)},
      ),
    );
    return [
      rule(
        'childAllowanceInCents',
        read: (r) => r.childAllowanceInCents,
        write: (r, v) => r.copyWith(childAllowanceInCents: v),
      ),
      rule(
        'defaultOvertimeRateInCents',
        read: (r) => r.defaultOvertimeRateInCents,
        write: (r, v) => r.copyWith(defaultOvertimeRateInCents: v),
      ),
      rule(
        'overtimeRateStepInCents',
        min: PayrollSettingsBounds.minOvertimeStepInCents,
        read: (r) => r.overtimeRateStepInCents,
        write: (r, v) => r.copyWith(overtimeRateStepInCents: v),
      ),
      rule(
        'iprFlatInCents',
        max: maxIpr(currency),
        read: (r) => r.iprFlatInCents,
        write: (r, v) => r.copyWith(iprFlatInCents: v),
      ),
      rule(
        'cnssPermille',
        unit: PayrollFieldUnit.permille,
        max: PayrollSettingsBounds.cnssPermille.max,
        read: (r) => r.cnssPermille,
        write: (r, v) => r.copyWith(cnssPermille: v),
      ),
    ];
  }

  static final List<PayrollConfigNumber> _wide = [
    PayrollConfigNumber(
      field: 'cnssEmployerPermille',
      unit: PayrollFieldUnit.permille,
      min: PayrollSettingsBounds.employerPermille.min,
      max: PayrollSettingsBounds.employerPermille.max,
      read: (s) => s.cnssEmployerPermille,
      write: (s, v) => s.copyWith(cnssEmployerPermille: v),
    ),
    PayrollConfigNumber(
      field: 'inppPermille',
      unit: PayrollFieldUnit.permille,
      min: PayrollSettingsBounds.employerPermille.min,
      max: PayrollSettingsBounds.employerPermille.max,
      read: (s) => s.inppPermille,
      write: (s, v) => s.copyWith(inppPermille: v),
    ),
    PayrollConfigNumber(
      field: 'onemPermille',
      unit: PayrollFieldUnit.permille,
      min: PayrollSettingsBounds.employerPermille.min,
      max: PayrollSettingsBounds.employerPermille.max,
      read: (s) => s.onemPermille,
      write: (s, v) => s.copyWith(onemPermille: v),
    ),
    PayrollConfigNumber(
      field: 'advanceMaxPercent',
      unit: PayrollFieldUnit.whole,
      min: PayrollSettingsBounds.advanceMaxPercent.min,
      max: PayrollSettingsBounds.advanceMaxPercent.max,
      read: (s) => s.advanceMaxPercent,
      write: (s, v) => s.copyWith(advanceMaxPercent: v),
    ),
    PayrollConfigNumber(
      field: 'loanMaxMonths',
      unit: PayrollFieldUnit.whole,
      min: PayrollSettingsBounds.loanMaxMonths.min,
      max: PayrollSettingsBounds.loanMaxMonths.max,
      read: (s) => s.loanMaxMonths,
      write: (s, v) => s.copyWith(loanMaxMonths: v),
    ),
  ];

  static final List<PayrollConfigNumber> _payments = [
    PayrollConfigNumber(
      field: PayrollSettingsDiff.paymentField('defaultSharePercent'),
      unit: PayrollFieldUnit.whole,
      min: 10,
      max: 100,
      read: (s) => s.payments.defaultSharePercent,
      write: (s, v) =>
          s.copyWith(payments: s.payments.copyWith(defaultSharePercent: v)),
    ),
    PayrollConfigNumber(
      field: PayrollSettingsDiff.paymentField('manualArrearMaxMonths'),
      unit: PayrollFieldUnit.whole,
      min: 1,
      max: 60,
      read: (s) => s.payments.manualArrearMaxMonths,
      write: (s, v) =>
          s.copyWith(payments: s.payments.copyWith(manualArrearMaxMonths: v)),
    ),
  ];

  /// Un plafond : 0 à l'écran, absent dans les réglages.
  static PayrollConfigNumber _limit(
    String name,
    String currency,
    Map<String, int> Function(PayrollPaymentSettings payments) read,
    PayrollPaymentSettings Function(
      PayrollPaymentSettings payments,
      Map<String, int> limits,
    )
    write,
  ) => PayrollConfigNumber(
    field: limitKey(name, currency),
    unit: PayrollFieldUnit.money,
    min: 0,
    max: maxAmount,
    currency: currency,
    read: (s) => read(s.payments)[currency] ?? 0,
    write: (s, v) {
      final limits = {...read(s.payments)}..remove(currency);
      if (v > 0) limits[currency] = v;
      return s.copyWith(payments: write(s.payments, limits));
    },
  );
}
