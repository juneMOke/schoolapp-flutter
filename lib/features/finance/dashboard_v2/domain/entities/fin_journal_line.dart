import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';

/// Le moyen d'un versement (contrat §3.3, `method`).
enum FinPaymentMethod {
  cash('CASH'),
  mobileMoney('MOBILE_MONEY'),
  other(null);

  const FinPaymentMethod(this.wire);
  final String? wire;

  static FinPaymentMethod fromWire(String? v) => switch (v) {
    'CASH' => cash,
    'MOBILE_MONEY' => mobileMoney,
    _ => other,
  };
}

/// L'opérateur d'un versement mobile money saisi au guichet (§2.5).
enum FinMobileMoneyOperator {
  mpesa('MPESA'),
  orangeMoney('ORANGE_MONEY'),
  airtelMoney('AIRTEL_MONEY');

  const FinMobileMoneyOperator(this.wire);
  final String wire;

  static FinMobileMoneyOperator? fromWire(String? v) {
    for (final o in values) {
      if (o.wire == v) return o;
    }
    return null;
  }
}

/// L'état d'un frais **juste après** ce versement — reconstitué, pas figé.
enum FinFeeStatusAfter { paid, partial, unknown }

/// La part d'un frais réglée par une ligne, en centimes de la **devise du
/// frais** (devise d'imputation, avenant A7) : [FinJournalLine.feeCurrency].
class FinJournalFeeItem extends Equatable {
  final String? feeItemId;
  final String? name;
  final int amountInCents;
  final FinFeeStatusAfter statusAfter;

  /// Le dû du frais, pour « acompte · sur {total} », dans la devise du frais.
  final Money? chargeTotal;

  const FinJournalFeeItem({
    this.feeItemId,
    this.name,
    required this.amountInCents,
    this.statusAfter = FinFeeStatusAfter.unknown,
    this.chargeTotal,
  });

  @override
  List<Object?> get props => [
    feeItemId,
    name,
    amountInCents,
    statusAfter,
    chargeTotal,
  ];
}

/// L'annulation d'un versement : jour où elle est faite (R3), auteur, motif.
/// `reasonCode == null` : un reçu annulé « sans motif » (historique, Q6).
class FinJournalCancellation extends Equatable {
  final DateTime at;
  final String? by;
  final String? reasonCode;
  final String? reason;
  final int? delayDays;

  const FinJournalCancellation({
    required this.at,
    this.by,
    this.reasonCode,
    this.reason,
    this.delayDays,
  });

  bool get withoutReason => reasonCode == null || reasonCode!.trim().isEmpty;

  @override
  List<Object?> get props => [at, by, reasonCode, reason, delayDays];
}

/// Une ligne du journal de caisse : **une ligne = un tender** (forme v1), donc
/// un versement mixte fait deux lignes sous le même numéro.
class FinJournalLine extends Equatable {
  final String paymentId;
  final String tenderId;
  final DateTime paidAt;
  final String? receiptNumber;
  final String? studentId;
  final String? academicYearId;
  final String? studentName;
  final String? firstName;
  final String? lastName;
  final String? surname;
  final String? classroomId;
  final String? classroom;
  final String? levelGroup;

  /// « Encaissé par » ; `null` sans humain.
  final String? collectedBy;
  final Money amount;
  final FinPaymentMethod method;
  final FinMobileMoneyOperator? mobileMoneyOperator;
  final String? externalReference;
  final FinJournalCancellation? cancellation;
  final String? payerName;
  final String? payerPhone;
  final String? payerRelationship;
  final List<Money> changeGiven;
  final int roundingInCents;

  /// Le croisement (frais en dollars réglé en francs) : la devise réglée et
  /// le taux du guichet. `null` hors croisement.
  final String? settledCurrency;
  final num? rate;
  final List<FinJournalFeeItem> feeItems;

  const FinJournalLine({
    required this.paymentId,
    required this.tenderId,
    required this.paidAt,
    required this.amount,
    this.receiptNumber,
    this.studentId,
    this.academicYearId,
    this.studentName,
    this.firstName,
    this.lastName,
    this.surname,
    this.classroomId,
    this.classroom,
    this.levelGroup,
    this.collectedBy,
    this.method = FinPaymentMethod.cash,
    this.mobileMoneyOperator,
    this.externalReference,
    this.cancellation,
    this.payerName,
    this.payerPhone,
    this.payerRelationship,
    this.changeGiven = const [],
    this.roundingInCents = 0,
    this.settledCurrency,
    this.rate,
    this.feeItems = const [],
  });

  bool get isCancelled => cancellation != null;

  /// Un croisement : la ligne a été reçue dans une autre devise que celle du
  /// frais réglé.
  bool get isConverted =>
      settledCurrency != null &&
      settledCurrency != amount.currency &&
      rate != null;

  /// La devise des frais réglés par cette ligne (devise d'imputation) : celle
  /// du croisement, sinon celle reçue.
  String get feeCurrency => settledCurrency ?? amount.currency;

  /// NOM POST-NOM Prénom, avec repli sur le nom servi.
  String get displayName {
    final parts = [
      lastName?.trim().toUpperCase(),
      surname?.trim().toUpperCase(),
      firstName?.trim(),
    ].whereType<String>().where((p) => p.isNotEmpty).toList();
    if (parts.isNotEmpty) return parts.join(' ');
    return studentName?.trim() ?? '';
  }

  @override
  List<Object?> get props => [
    paymentId,
    tenderId,
    paidAt,
    receiptNumber,
    studentId,
    academicYearId,
    studentName,
    firstName,
    lastName,
    surname,
    classroomId,
    classroom,
    levelGroup,
    collectedBy,
    amount,
    method,
    mobileMoneyOperator,
    externalReference,
    cancellation,
    payerName,
    payerPhone,
    payerRelationship,
    changeGiven,
    roundingInCents,
    settledCurrency,
    rate,
    feeItems,
  ];
}
