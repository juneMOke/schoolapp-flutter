import 'package:school_app_flutter/features/finance/offline/domain/entities/local_finance_entities.dart';

/// Modèle de la table `payment_allocations` (append-only).
class PaymentAllocationLocalModel {
  final String id;
  final String clientUuid;
  final String paymentId;
  final String? studentChargeId;

  /// Ligne de grille payée (v38). **De meilleure autorité que
  /// [studentChargeId]** : un tarif vient toujours du référentiel servi par le
  /// serveur, il ne peut donc jamais être provisoire — même quand la créance
  /// qu'il porte a été fabriquée hors ligne. C'est lui qui départage deux
  /// tranches d'un même frais, que `fee_code` ne distingue plus.
  ///
  /// `null` est légitime : créance *ad hoc*, hors grille.
  final String? feeTariffId;
  final String feeCode;
  final String studentChargeLabel;
  final int amountInCents;
  final String currency;

  /// Correction de niveau qui a posé cette **ligne de transfert** (v82), `null`
  /// pour une imputation du guichet. Une ligne de transfert va par paire qui
  /// s'annule sur le même versement ; seul le serveur en écrit.
  final String? levelCorrectionId;

  /// Ligne de **report** d'une révision du barème, et le remboursement à faire
  /// qu'elle nourrit (v207). Comme un transfert : elle compte dans les soldes,
  /// jamais sur le reçu ; seul le serveur en écrit.
  final String? revisionId;
  final String? refundDueId;

  const PaymentAllocationLocalModel({
    required this.id,
    required this.clientUuid,
    required this.paymentId,
    this.studentChargeId,
    this.feeTariffId,
    required this.feeCode,
    required this.studentChargeLabel,
    required this.amountInCents,
    required this.currency,
    this.levelCorrectionId,
    this.revisionId,
    this.refundDueId,
  });

  bool get isLevelCorrectionTransfer => levelCorrectionId != null;

  Map<String, Object?> toMap() => {
    'id': id,
    'client_uuid': clientUuid,
    'payment_id': paymentId,
    'student_charge_id': studentChargeId,
    'fee_tariff_id': feeTariffId,
    'fee_code': feeCode,
    'student_charge_label': studentChargeLabel,
    'amount_in_cents': amountInCents,
    'currency': currency,
    'level_correction_id': levelCorrectionId,
    'revision_id': revisionId,
    'refund_due_id': refundDueId,
  };

  /// Même imputation, rattachée à une autre créance (re-résolution d'un uuid
  /// périmé au moment de l'écriture — cf.
  /// `FinancePaymentWriteDao._resolveChargeLink`).
  PaymentAllocationLocalModel withStudentChargeId(String? id) =>
      PaymentAllocationLocalModel(
        id: this.id,
        clientUuid: clientUuid,
        paymentId: paymentId,
        studentChargeId: id,
        feeTariffId: feeTariffId,
        feeCode: feeCode,
        studentChargeLabel: studentChargeLabel,
        amountInCents: amountInCents,
        currency: currency,
        levelCorrectionId: levelCorrectionId,
        revisionId: revisionId,
        refundDueId: refundDueId,
      );

  /// Colonnes dont le PULL est autoritaire (`openapi_billing_sync`
  /// §PaymentDelta.allocations : `id, studentChargeId?, feeCode,
  /// amountInCents`).
  ///
  /// **Exclut `student_charge_label` et `client_uuid`** : le contrat ne porte
  /// pas le libellé, le DTO le replie donc sur le `fee_code` — le réécrire
  /// remplacerait « Minerval Trimestre 1 » par « TUITION » sur le reçu
  /// réimprimé. Le libellé est FIGÉ au versement, il n'est jamais retiré.
  ///
  /// **`student_charge_id` n'est écrit que s'il est RÉSOLU** : le contrat le
  /// déclare `nullable` (créance pas encore matérialisée côté serveur). Un
  /// `null` du pull est une absence d'information, pas une rétractation — le
  /// propager effacerait le lien établi au versement ou par le remap de l'ACK.
  /// L'imputation disparaîtrait alors du détail du frais et, paiement encore
  /// pending, du `paid_pending` : le montant redeviendrait dû (FRONT §5).
  ///
  /// **`fee_tariff_id` en est exclu pour la même raison** : `PaymentDelta` ne le
  /// porte pas, le DTO le laisse donc à `null`. L'écrire effacerait, au premier
  /// pull qui repasse sur la ligne, le tarif figé à l'encaissement — celui-là
  /// même qui dit sur quelle tranche l'argent a été reçu.
  ///
  /// **`level_correction_id` n'est écrit que présent** : une ligne de transfert
  /// ne redevient jamais une imputation du guichet, et un delta scellé avant
  /// le lot F du back ne la porte pas. Même règle pour `revision_id` et
  /// `refund_due_id`.
  Map<String, Object?> toPullPatch() => {
    'payment_id': paymentId,
    if (studentChargeId != null) 'student_charge_id': studentChargeId,
    'fee_code': feeCode,
    'amount_in_cents': amountInCents,
    'currency': currency,
    if (levelCorrectionId != null) 'level_correction_id': levelCorrectionId,
    if (revisionId != null) 'revision_id': revisionId,
    if (refundDueId != null) 'refund_due_id': refundDueId,
  };

  factory PaymentAllocationLocalModel.fromMap(Map<String, Object?> m) =>
      PaymentAllocationLocalModel(
        id: m['id'] as String,
        clientUuid: m['client_uuid'] as String,
        paymentId: m['payment_id'] as String,
        studentChargeId: m['student_charge_id'] as String?,
        feeTariffId: m['fee_tariff_id'] as String?,
        feeCode: m['fee_code'] as String,
        studentChargeLabel: m['student_charge_label'] as String,
        amountInCents: (m['amount_in_cents'] as int?) ?? 0,
        currency: m['currency'] as String,
        levelCorrectionId: m['level_correction_id'] as String?,
        revisionId: m['revision_id'] as String?,
        refundDueId: m['refund_due_id'] as String?,
      );

  /// Le payeur et la date sont repliés depuis le paiement JOINT par l'appelant
  /// (ils ne sont pas des colonnes de `payment_allocations`) ; absents, l'entité
  /// les laisse nuls.
  ///
  /// Les trois noms sont `String?` sans défaut : depuis la V114 serveur, un
  /// encaissement peut n'en porter aucun. Un défaut `''` confondrait « le
  /// versement n'a pas été joint » avec « le versement n'a pas de payeur », et
  /// l'écran ne peut choisir sa mention qu'en les distinguant.
  LocalPaymentAllocation toEntity({
    String? payerFirstName,
    String? payerLastName,
    String? payerMiddleName,
    String? payerPhoneNumber,
    String? paidAt,
    String? feeTariffCode,
  }) => LocalPaymentAllocation(
    id: id,
    paymentId: paymentId,
    studentChargeId: studentChargeId,
    feeCode: feeCode,
    studentChargeLabel: studentChargeLabel,
    amountInCents: amountInCents,
    currency: currency,
    payerFirstName: payerFirstName,
    payerLastName: payerLastName,
    payerMiddleName: payerMiddleName,
    payerPhoneNumber: payerPhoneNumber,
    paidAt: paidAt,
    feeTariffCode: feeTariffCode,
  );
}
