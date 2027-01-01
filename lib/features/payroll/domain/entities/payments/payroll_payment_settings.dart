import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';

/// Un choix d'une liste de l'école (façon de donner l'accord, motif de
/// signalement) : il s'archive, il ne s'efface pas.
class PayrollChoice extends Equatable {
  final String code;
  final String label;
  final bool archived;

  const PayrollChoice({
    required this.code,
    required this.label,
    this.archived = false,
  });

  @override
  List<Object?> get props => [code, label, archived];
}

/// Les réglages des paiements (contrat Paie v2, §6, bloc `payments`).
class PayrollPaymentSettings extends Equatable {
  final int defaultSharePercent;

  /// Par code ISO, en centimes.
  final Map<String, int> defaultRoundingSteps;
  final bool declarationEnabled;

  /// Par code ISO ; une devise absente n'a pas de plafond.
  final Map<String, int> declarationLimits;
  final bool declarationProofRequired;
  final List<PayrollChoice> approvalMethods;
  final List<PayrollChoice> flagReasons;
  final bool circuitRequired;
  final PayrollArrearsOrder arrearsOrder;
  final List<ManualArrearNature> manualArrearNatures;
  final int manualArrearMaxMonths;
  final Map<String, int> manualArrearDeclarationLimits;
  final bool openingBalanceProofRequired;

  /// « Fait à … » ; `null` = la ville de l'école.
  final String? payslipPlace;

  /// Le serveur a-t-il servi ce bloc ? Sinon ces valeurs sont les défauts :
  /// elles ne se modifient pas et ne remontent pas.
  final bool isServed;

  const PayrollPaymentSettings({
    this.defaultSharePercent = 100,
    this.defaultRoundingSteps = const {
      CurrencyCode.usd: 1,
      CurrencyCode.cdf: 10000,
    },
    this.declarationEnabled = false,
    this.declarationLimits = const {},
    this.declarationProofRequired = false,
    this.approvalMethods = const [],
    this.flagReasons = const [],
    this.circuitRequired = false,
    this.arrearsOrder = PayrollArrearsOrder.oldestFirst,
    this.manualArrearNatures = ManualArrearNature.selectable,
    this.manualArrearMaxMonths = 30,
    this.manualArrearDeclarationLimits = const {},
    this.openingBalanceProofRequired = false,
    this.payslipPlace,
    this.isServed = false,
  });

  /// [payslipPlace] se pose par une fonction : `null` y est une valeur, « la
  /// ville de l'école ».
  PayrollPaymentSettings copyWith({
    int? defaultSharePercent,
    Map<String, int>? defaultRoundingSteps,
    bool? declarationEnabled,
    Map<String, int>? declarationLimits,
    bool? declarationProofRequired,
    List<PayrollChoice>? approvalMethods,
    List<PayrollChoice>? flagReasons,
    bool? circuitRequired,
    PayrollArrearsOrder? arrearsOrder,
    List<ManualArrearNature>? manualArrearNatures,
    int? manualArrearMaxMonths,
    Map<String, int>? manualArrearDeclarationLimits,
    bool? openingBalanceProofRequired,
    String? Function()? payslipPlace,
  }) => PayrollPaymentSettings(
    defaultSharePercent: defaultSharePercent ?? this.defaultSharePercent,
    defaultRoundingSteps: defaultRoundingSteps ?? this.defaultRoundingSteps,
    declarationEnabled: declarationEnabled ?? this.declarationEnabled,
    declarationLimits: declarationLimits ?? this.declarationLimits,
    declarationProofRequired:
        declarationProofRequired ?? this.declarationProofRequired,
    approvalMethods: approvalMethods ?? this.approvalMethods,
    flagReasons: flagReasons ?? this.flagReasons,
    circuitRequired: circuitRequired ?? this.circuitRequired,
    arrearsOrder: arrearsOrder ?? this.arrearsOrder,
    manualArrearNatures: manualArrearNatures ?? this.manualArrearNatures,
    manualArrearMaxMonths: manualArrearMaxMonths ?? this.manualArrearMaxMonths,
    manualArrearDeclarationLimits:
        manualArrearDeclarationLimits ?? this.manualArrearDeclarationLimits,
    openingBalanceProofRequired:
        openingBalanceProofRequired ?? this.openingBalanceProofRequired,
    payslipPlace: payslipPlace == null ? this.payslipPlace : payslipPlace(),
    isServed: isServed,
  );

  static const PayrollPaymentSettings defaults = PayrollPaymentSettings();

  static const int maxActiveChoices = 10;
  static const int maxPayslipPlaceLength = 80;

  int roundingStepOf(String currency) =>
      defaultRoundingSteps[CurrencyCode.normalize(currency)] ?? 1;

  int? declarationLimitOf(String currency) =>
      declarationLimits[CurrencyCode.normalize(currency)];

  int? manualArrearLimitOf(String currency) =>
      manualArrearDeclarationLimits[CurrencyCode.normalize(currency)];

  List<PayrollChoice> get activeApprovalMethods => [
    for (final choice in approvalMethods)
      if (!choice.archived) choice,
  ];

  List<PayrollChoice> get activeFlagReasons => [
    for (final choice in flagReasons)
      if (!choice.archived) choice,
  ];

  /// Les bornes du serveur (§6) ; le nom du premier champ fautif, ou `null`.
  String? get invalidField {
    bool active(List<PayrollChoice> list) {
      final count = list.where((choice) => !choice.archived).length;
      return count >= 1 &&
          count <= maxActiveChoices &&
          list.every((c) => c.code.isNotEmpty && c.label.trim().isNotEmpty);
    }

    bool positive(Map<String, int> limits) => limits.values.every((v) => v > 0);
    if (defaultSharePercent < 10 || defaultSharePercent > 100) {
      return 'defaultSharePercent';
    }
    if (defaultRoundingSteps.values.any((step) => step < 1)) {
      return 'defaultRoundingSteps';
    }
    if (!positive(declarationLimits)) return 'declarationLimits';
    if (!active(approvalMethods)) return 'approvalMethods';
    if (!active(flagReasons)) return 'flagReasons';
    if (manualArrearNatures.isEmpty) return 'manualArrearNatures';
    if (manualArrearMaxMonths < 1 || manualArrearMaxMonths > 60) {
      return 'manualArrearMaxMonths';
    }
    if (!positive(manualArrearDeclarationLimits)) {
      return 'manualArrearDeclarationLimits';
    }
    if ((payslipPlace?.length ?? 0) > maxPayslipPlaceLength) {
      return 'payslipPlace';
    }
    return null;
  }

  @override
  List<Object?> get props => [
    defaultSharePercent,
    defaultRoundingSteps,
    declarationEnabled,
    declarationLimits,
    declarationProofRequired,
    approvalMethods,
    flagReasons,
    circuitRequired,
    arrearsOrder,
    manualArrearNatures,
    manualArrearMaxMonths,
    manualArrearDeclarationLimits,
    openingBalanceProofRequired,
    payslipPlace,
    isServed,
  ];
}
