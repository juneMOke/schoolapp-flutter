import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';

/// Le moyen d'un versement, tel que la fiche le nomme.
enum ReceiptMethod { cash, mobileMoney, other }

/// L'opérateur d'un versement mobile money saisi au guichet.
enum ReceiptOperator { mpesa, orangeMoney, airtelMoney }

/// Un frais réglé par ce versement : « soldé », ou « acompte · sur {total} ».
/// [amount] est dans la **devise du frais** (devise d'imputation, avenant
/// A7) : la fiche montre un bloc par devise de frais réglée. Une ligne de
/// report (`revisionId`) ou de remboursement (`refundDueId`) n'y figure
/// jamais : elle n'est pas une part de ce versement au guichet.
class ReceiptAllocation extends Equatable {
  final String label;
  final Money amount;

  /// `true` soldé, `false` acompte, `null` inconnu.
  final bool? settled;

  /// Le dû du frais, pour « acompte · sur {total} ».
  final Money? total;

  const ReceiptAllocation({
    required this.label,
    required this.amount,
    this.settled,
    this.total,
  });

  @override
  List<Object?> get props => [label, amount, settled, total];
}

/// L'annulation d'un versement : jour, heure, auteur, motif (R10).
class ReceiptCancellation extends Equatable {
  /// `null` tant que le serveur ne l'a pas dit.
  final DateTime? at;
  final String? by;
  final String? reasonCode;
  final String? reason;

  const ReceiptCancellation({this.at, this.by, this.reasonCode, this.reason});

  @override
  List<Object?> get props => [at, by, reasonCode, reason];
}

/// La fiche d'un reçu (FtbRecu), en modèle de vue **neutre** : le tableau de
/// bord la compose depuis une ligne du journal (photo serveur), l'Encaissement
/// depuis un versement de la tablette. Elle ne lit rien d'autre pour
/// s'afficher ; ses gestes vérifient eux-mêmes la présence locale.
class ReceiptSheetModel extends Equatable {
  final String paymentId;
  final String? receiptNumber;
  final Money amount;

  /// Les autres devises reçues par le même versement (dollars et francs).
  final List<Money> otherAmounts;
  final DateTime paidAt;
  final ReceiptMethod method;
  final ReceiptOperator? operator;
  final String? externalReference;
  final String? payerPhone;
  final String? collectedBy;
  final String? payerName;
  final String studentName;
  final String? studentId;
  final String? academicYearId;
  final String? firstName;
  final String? lastName;
  final String? surname;
  final String? classroom;
  final String? levelGroup;

  /// La devise du frais réglé et le taux du guichet, pour une conversion.
  final String? convertedFrom;
  final num? rate;

  /// La monnaie rendue au parent (« Rendu de monnaie », avenant A8).
  final List<Money> changeGiven;
  final List<ReceiptAllocation> allocations;
  final ReceiptCancellation? cancellation;

  const ReceiptSheetModel({
    required this.paymentId,
    required this.amount,
    required this.paidAt,
    required this.studentName,
    this.otherAmounts = const [],
    this.receiptNumber,
    this.method = ReceiptMethod.cash,
    this.operator,
    this.externalReference,
    this.payerPhone,
    this.collectedBy,
    this.payerName,
    this.studentId,
    this.academicYearId,
    this.firstName,
    this.lastName,
    this.surname,
    this.classroom,
    this.levelGroup,
    this.convertedFrom,
    this.rate,
    this.changeGiven = const [],
    this.allocations = const [],
    this.cancellation,
  });

  bool get isCancelled => cancellation != null;

  /// Tout ce que le tiroir a reçu, une entrée par devise.
  List<Money> get received => [amount, ...otherAmounts];

  /// Reçu dans une autre devise que celle du frais, ou avec un rendu.
  bool get isConverted => convertedFrom != null || changeGiven.isNotEmpty;

  /// La fiche après une annulation posée sur cette tablette.
  ReceiptSheetModel cancelled(ReceiptCancellation c) => ReceiptSheetModel(
    paymentId: paymentId,
    amount: amount,
    otherAmounts: otherAmounts,
    paidAt: paidAt,
    studentName: studentName,
    receiptNumber: receiptNumber,
    method: method,
    operator: operator,
    externalReference: externalReference,
    payerPhone: payerPhone,
    collectedBy: collectedBy,
    payerName: payerName,
    studentId: studentId,
    academicYearId: academicYearId,
    firstName: firstName,
    lastName: lastName,
    surname: surname,
    classroom: classroom,
    levelGroup: levelGroup,
    convertedFrom: convertedFrom,
    rate: rate,
    changeGiven: changeGiven,
    allocations: allocations,
    cancellation: c,
  );

  @override
  List<Object?> get props => [
    paymentId,
    receiptNumber,
    amount,
    otherAmounts,
    paidAt,
    method,
    operator,
    externalReference,
    payerPhone,
    collectedBy,
    payerName,
    studentName,
    studentId,
    academicYearId,
    firstName,
    lastName,
    surname,
    classroom,
    levelGroup,
    convertedFrom,
    rate,
    changeGiven,
    allocations,
    cancellation,
  ];

  /// Les parts, groupées par devise de frais réglée, dans l'ordre d'arrivée.
  Map<String, List<ReceiptAllocation>> get allocationsByCurrency {
    final out = <String, List<ReceiptAllocation>>{};
    for (final a in allocations) {
      (out[a.amount.currency] ??= []).add(a);
    }
    return out;
  }
}

/// Ce que la fiche rend à sa fermeture.
class ReceiptSheetResult {
  /// Le versement vient d'être annulé depuis la fiche (M8 : éclat rouge).
  final bool cancelled;

  const ReceiptSheetResult({this.cancelled = false});
}

/// « Corriger » : l'Encaissement s'ouvre en contexte de correction, avec le
/// motif choisi dans la fiche ; c'est sa confirmation qui envoie le geste
/// atomique (contrat §3.4).
typedef ReceiptCorrect =
    Future<void> Function(
      String paymentId,
      String studentId,
      String academicYearId,
      PaymentCorrectionReason reason,
      String? reasonDetail,
    );
