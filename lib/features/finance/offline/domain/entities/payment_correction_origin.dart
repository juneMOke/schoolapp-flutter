import 'package:equatable/equatable.dart';

/// Une imputation du versement à corriger.
class PaymentCorrectionOriginAllocation extends Equatable {
  final String? studentChargeId;
  final String feeCode;
  final int amountInCents;
  final String currency;

  const PaymentCorrectionOriginAllocation({
    this.studentChargeId,
    required this.feeCode,
    required this.amountInCents,
    required this.currency,
  });

  @override
  List<Object?> get props => [
    studentChargeId,
    feeCode,
    amountInCents,
    currency,
  ];
}

/// Une ligne d'encaissement de l'origine : ce que le tiroir a reçu, et la
/// journée de caisse où ça compte (audit FAC-05).
class PaymentCorrectionOriginTender extends Equatable {
  final int amountInCents;
  final String currency;

  /// `yyyy-MM-dd`, `null` hors caisse ; n'a de sens que si [cashDayKnown].
  final String? cashDay;
  final bool cashDayKnown;

  /// Entrée après la clôture de sa journée : elle attend peut-être encore la
  /// réponse de la caisse, et la tablette ne sait pas laquelle.
  final bool afterClosure;

  const PaymentCorrectionOriginTender({
    required this.amountInCents,
    required this.currency,
    this.cashDay,
    this.cashDayKnown = false,
    this.afterClosure = false,
  });

  @override
  List<Object?> get props => [
    amountInCents,
    currency,
    cashDay,
    cashDayKnown,
    afterClosure,
  ];
}

/// Le versement à corriger, tel qu'il faut le remettre sous les yeux du
/// caissier : ce qu'il imputait, dans quelle devise le tiroir l'a reçu, et
/// qui l'a payé. De quoi pré-remplir le formulaire du remplaçant.
class PaymentCorrectionOrigin extends Equatable {
  final String paymentId;
  final String studentId;
  final String? academicYearId;

  /// ISO-8601, la date d'origine (D2 : le remplaçant la reprend).
  final String paidAt;

  final String? payerFirstName;
  final String? payerLastName;
  final String? payerMiddleName;
  final String? payerPhoneNumber;

  final List<PaymentCorrectionOriginAllocation> allocations;

  /// Pour chaque devise de créance, la devise que le tiroir a reçue quand
  /// elle en diffère (D7 : le moyen de paiement de l'origine est repris).
  final Map<String, String> tenderCurrencyByChargeCurrency;

  /// Ce que le tiroir a **reçu**, ligne par ligne (`payment_tenders`). Vide
  /// pour un versement antérieur aux tenders.
  final List<PaymentCorrectionOriginTender> tenders;

  /// Versé en espèces : seul un versement en espèces touche la caisse.
  final bool isCash;

  /// Le perçu, additionné par devise de caisse — jamais entre devises.
  Map<String, int> get tenderedCentsByCurrency {
    final sums = <String, int>{};
    for (final t in tenders) {
      sums[t.currency] = (sums[t.currency] ?? 0) + t.amountInCents;
    }
    return sums;
  }

  const PaymentCorrectionOrigin({
    required this.paymentId,
    required this.studentId,
    this.academicYearId,
    required this.paidAt,
    this.payerFirstName,
    this.payerLastName,
    this.payerMiddleName,
    this.payerPhoneNumber,
    this.allocations = const [],
    this.tenderCurrencyByChargeCurrency = const {},
    this.tenders = const [],
    this.isCash = true,
  });

  /// Ce que l'origine imputait, par créance — **net** des lignes de transfert
  /// d'une correction de niveau (`loadOrigin`).
  Map<String, int> get centsByCharge => {
    for (final a in allocations)
      if (a.studentChargeId != null) a.studentChargeId!: a.amountInCents,
  };

  @override
  List<Object?> get props => [
    paymentId,
    studentId,
    academicYearId,
    paidAt,
    payerFirstName,
    payerLastName,
    payerMiddleName,
    payerPhoneNumber,
    allocations,
    tenderCurrencyByChargeCurrency,
    tenders,
    isCash,
  ];
}
