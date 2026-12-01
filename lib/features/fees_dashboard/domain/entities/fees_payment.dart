import 'package:equatable/equatable.dart';

/// L'état des créances d'une rubrique **juste après** ce paiement.
///
/// ⚠️ **Reconstitué à la lecture, pas figé** : l'attendu lu est celui
/// d'aujourd'hui, et un paiement antérieur annulé depuis sort du cumul. Seul le
/// reçu scellé garde la vérité du jour.
enum FeesFeeCodeStatus {
  /// Soldé : toutes les créances de la nature touchées par ce paiement.
  paid,

  /// Acompte : il en reste au moins une à régler.
  partial;

  static FeesFeeCodeStatus? fromWire(Object? raw) =>
      switch (raw is String ? raw.trim().toUpperCase() : null) {
        'PAID' => FeesFeeCodeStatus.paid,
        'PARTIAL' => FeesFeeCodeStatus.partial,
        _ => null,
      };
}

/// Une rubrique réglée par une ligne, en devise **reçue**.
class FeesPaymentFeeCode extends Equatable {
  /// `null` = part non ventilée.
  final String? code;
  final String? label;
  final int amount;

  /// `null` sur la part non ventilée, ou sur une valeur inconnue.
  final FeesFeeCodeStatus? statusAfter;

  const FeesPaymentFeeCode({
    required this.code,
    required this.label,
    required this.amount,
    this.statusAfter,
  });

  @override
  List<Object?> get props => [code, label, amount, statusAfter];
}

/// Une **ligne d'encaissement** : un paiement payé en $ et en FC en fait deux,
/// voisines, sous le même numéro — ce n'est pas un doublon.
class FeesPayment extends Equatable {
  /// Clé de liste, jamais affichée.
  final String paymentId;
  final String tenderId;
  final DateTime paidAt;

  /// Le numéro scellé, lu tel quel ; `null` pour un rattrapage sans pièce.
  final String? receiptNumber;

  final String? studentId;

  /// Le nom composé par le serveur ; les composants servent à l'ordre
  /// NOM POST-NOM PRÉNOM de l'app et à ouvrir la fiche.
  final String? studentName;
  final String? firstName;
  final String? lastName;
  final String? surname;

  /// Affectation **active** de l'élève (pas celle du jour du paiement) ;
  /// `null` = non affecté.
  final String? classroomId;
  final String? classroom;

  /// Le caissier ; `null` sans humain résolu.
  final String? collectedBy;

  /// Montant net conservé, en centimes de [currency] (devise reçue).
  final int amount;
  final String currency;

  /// Σ amount = [amount]. Montant décroissant, non ventilée en dernier.
  final List<FeesPaymentFeeCode> feeCodes;

  const FeesPayment({
    required this.paymentId,
    required this.tenderId,
    required this.paidAt,
    required this.amount,
    required this.currency,
    this.receiptNumber,
    this.studentId,
    this.studentName,
    this.firstName,
    this.lastName,
    this.surname,
    this.classroomId,
    this.classroom,
    this.collectedBy,
    this.feeCodes = const [],
  });

  @override
  List<Object?> get props => [
    paymentId,
    tenderId,
    paidAt,
    receiptNumber,
    studentId,
    studentName,
    firstName,
    lastName,
    surname,
    classroomId,
    classroom,
    collectedBy,
    amount,
    currency,
    feeCodes,
  ];
}
