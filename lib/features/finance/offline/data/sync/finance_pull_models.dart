// DTOs de pull delta (FF-Lot 2). Grille tarifaire + grand-livre autoritaire.
// Réponses serveur (fromJson) → converties en modèles locaux au upsert.

import 'package:school_app_flutter/core/money/decimal_rate.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/helpers/epoch_iso_helper.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/finance_local_models.dart';

/// Mappe une liste serveur en **tolérant les lignes malformées** : une ligne
/// dont le `fromJson` lève est ignorée au lieu de faire échouer toute la page.
///
/// Money-grade — sans ça, un seul enregistrement fautif (champ requis à `null`,
/// montant absent) fige le curseur de la ressource : le cycle re-tire la même
/// page indéfiniment et le miroir local reste gelé, invisible pour le caissier.
/// La ligne écartée réapparaîtra au prochain delta une fois le serveur corrigé.
/// (Pour un paiement, l'échec d'une allocation nested écarte le paiement ENTIER
/// via ce même filet au niveau de la page — jamais une application partielle.)
List<T> _lenientList<T>(dynamic raw, T Function(Map<String, dynamic>) parse) {
  final out = <T>[];
  for (final e in (raw as List<dynamic>? ?? const [])) {
    try {
      out.add(parse(e as Map<String, dynamic>));
    } catch (_) {
      // Ligne écartée : le curseur avance, la ressource ne fige pas.
    }
  }
  return out;
}

// `FeeTariffDto` / `FeeTariffDelta` — **RETIRÉS (ADR-015 F8)**. Ils décodaient
// `GET /api/v1/sync/finance/tariffs`, que rien n'appelait : la grille tarifaire
// descend en réalité par le bundle référentiel d'Inscription
// (`RefFeeTariffDto`), qui l'écrit dans la MÊME table locale `fee_tariffs`.
// Deux décodeurs pour une table, un seul branché — celui qui restait donnait à
// croire que Finance tirait ses propres tarifs.

class StudentChargeDto {
  final String id;
  final String studentId;
  final String? academicYearId;
  final String? schoolLevelId;
  final String? schoolLevelGroupId;
  final String? feeTariffId;
  final String feeCode;
  final String label;
  final int expectedAmountInCents;
  final int amountPaidInCents; // autoritaire
  final String currency;
  final String status;
  final String? dueAt;
  final int version;

  /// Finances v2 : le frais, le rang de l'échéance, leur nombre, et l'instant
  /// de la dernière révision rétroactive du barème.
  final String? feeItemId;
  final int? installmentRank;
  final int? installmentCount;
  final String? revisedAt;

  const StudentChargeDto({
    required this.id,
    required this.studentId,
    this.academicYearId,
    this.schoolLevelId,
    this.schoolLevelGroupId,
    this.feeTariffId,
    required this.feeCode,
    required this.label,
    required this.expectedAmountInCents,
    required this.amountPaidInCents,
    required this.currency,
    required this.status,
    this.dueAt,
    this.version = 0,
    this.feeItemId,
    this.installmentRank,
    this.installmentCount,
    this.revisedAt,
  });

  factory StudentChargeDto.fromJson(Map<String, dynamic> j) => StudentChargeDto(
    id: j['id'] as String,
    studentId: j['studentId'] as String,
    academicYearId: j['academicYearId'] as String?,
    schoolLevelId: j['schoolLevelId'] as String?,
    schoolLevelGroupId: j['schoolLevelGroupId'] as String?,
    feeTariffId: j['feeTariffId'] as String?,
    feeCode: j['feeCode'] as String,
    label: j['label'] as String,
    expectedAmountInCents: (j['expectedAmountInCents'] as num).toInt(),
    amountPaidInCents: (j['amountPaidInCents'] as num?)?.toInt() ?? 0,
    currency: j['currency'] as String,
    status: (j['status'] as String?) ?? 'DUE',
    dueAt: j['dueAt'] as String?,
    version: (j['version'] as num?)?.toInt() ?? 0,
    feeItemId: j['feeItemId'] as String?,
    installmentRank: (j['installmentRank'] as num?)?.toInt(),
    installmentCount: (j['installmentCount'] as num?)?.toInt(),
    revisedAt: j['revisedAt'] as String?,
  );

  /// Autoritaire : `amount_paid` ET `optimistic_paid` alignés sur le serveur.
  StudentChargeLocalModel toLocalModel(int now) => StudentChargeLocalModel(
    id: id,
    studentId: studentId,
    academicYearId: academicYearId,
    schoolLevelId: schoolLevelId,
    schoolLevelGroupId: schoolLevelGroupId,
    feeTariffId: feeTariffId,
    feeCode: feeCode,
    label: label,
    expectedAmountInCents: expectedAmountInCents,
    amountPaidInCents: amountPaidInCents,
    optimisticPaidInCents: amountPaidInCents,
    currency: currency,
    // Le contrat de pull émet UNPAID ; le local (créances offline) émet DUE —
    // sémantiquement identiques (rien payé). On normalise pour ne pas mélanger
    // les deux vocabulaires dans la colonne `status`.
    status: status == 'UNPAID' ? 'DUE' : status,
    dueAt: dueAt,
    version: version,
    feeItemId: feeItemId,
    installmentRank: installmentRank,
    installmentCount: installmentCount,
    revisedAt: revisedAt,
    syncStatus: 'SYNCED',
    syncedAt: now,
    updatedAt: now,
  );
}

class PaymentDto {
  final String id;
  final String studentId;
  final String? academicYearId;
  final String? method;
  final String paidAt;
  final String? payerFirstName;
  final String? payerLastName;
  final String? payerMiddleName;

  /// Numéro du payeur (v28). Absent des deltas scellés avant l'évolution du
  /// contrat : il ne sert donc qu'à HYDRATER une ligne inconnue (versement d'un
  /// autre poste), jamais à patcher une ligne que ce poste a saisie —
  /// cf. `PaymentLocalModel.toPullPatch`.
  final String? payerPhoneNumber;
  final String? status;

  /// UUID du reçu scellé, porté par `PaymentDelta` (v19). Le serveur l'envoyait
  /// déjà ; le client ne le lisait pas. C'est le seul chemin vers le reçu
  /// définitif d'un versement encaissé sur un AUTRE poste — celui-ci n'a jamais
  /// eu de ligne `generated_documents` locale.
  final String? receiptId;

  /// Encaisseur attribué par le serveur (v29). `GET /sync/payments` l'APLATIT
  /// en deux champs, là où les routes back-office rendent un objet
  /// `collectedBy { id, firstName, lastName }` — le flux de synchro est le seul
  /// contrat que lit ce client.
  final String? collectedById;
  final String? collectedByName;

  /// L'extourne (V122), ISO-8601. `null` = versement en vigueur.
  ///
  /// C'est ce qui permet de **barrer** un encaissement au lieu de le voir
  /// disparaître : une ligne supprimée n'a plus de `server_updated_at` à
  /// comparer et ne peut être annoncée par aucun delta.
  final String? cancelledAt;

  /// Le versement que celui-ci remplace (B5, additif). `null` tant que le
  /// serveur ne le sert pas, ou pour un encaissement ordinaire.
  final String? replacesPaymentId;

  /// Le récit d'une annulation (B5, additif) : un NOM, jamais une adresse de
  /// connexion ; le motif libre ; son code ; l'argent a-t-il bougé.
  final String? cancelledBy;
  final String? cancellationReason;
  final String? cancellationReasonCode;
  final bool? cancellationCashMoved;

  /// Doublon possible (audit FAC-11) ; [duplicateSignalKnown] dit si le
  /// serveur a écrit la clé, même nulle.
  final String? possibleDuplicateOf;
  final bool duplicateSignalKnown;

  /// Guichet v2 : le lien du payeur (§2.3), l'opérateur et la référence d'un
  /// mobile money (§2.5), le rendu avec sa journée de caisse (§2.2 B). Absents
  /// ou vides, ils n'effacent rien (`PaymentLocalModel.toPullPatch`).
  final String? payerRelationship;
  final String? mobileMoneyOperator;
  final String? externalReference;
  final List<PaymentChangeGiven> changeGiven;

  const PaymentDto({
    required this.id,
    required this.studentId,
    this.academicYearId,
    this.method,
    required this.paidAt,
    this.payerFirstName,
    this.payerLastName,
    this.payerMiddleName,
    this.payerPhoneNumber,
    this.status,
    this.receiptId,
    this.collectedById,
    this.collectedByName,
    this.cancelledAt,
    this.replacesPaymentId,
    this.cancelledBy,
    this.cancellationReason,
    this.cancellationReasonCode,
    this.cancellationCashMoved,
    this.possibleDuplicateOf,
    this.duplicateSignalKnown = false,
    this.payerRelationship,
    this.mobileMoneyOperator,
    this.externalReference,
    this.changeGiven = const [],
  });

  /// Une chaîne non vide, `null` sinon : une valeur blanche ne doit pas
  /// recouvrir ce que le poste a saisi.
  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  /// Le rendu, **sans jamais faire échouer le versement** : une entrée
  /// illisible est écartée, l'argent du versement reste.
  static List<PaymentChangeGiven> _changeGivenOf(Object? raw) => [
    if (raw is List)
      for (final entry in raw)
        if (entry is Map<String, dynamic>)
          ?PaymentChangeGiven.tryFromJson(entry),
  ];

  factory PaymentDto.fromJson(Map<String, dynamic> j) => PaymentDto(
    id: j['id'] as String,
    studentId: j['studentId'] as String,
    academicYearId: j['academicYearId'] as String?,
    method: j['method'] as String?,
    paidAt: j['paidAt'] as String,
    // ⚠️ **Aucun repli sur `''`.** Le serveur rend `null` sur un encaissement
    // anonyme (V114), et le replier écrirait en base un nom de longueur zéro —
    // c'est-à-dire la confusion même que la V114 a supprimée. `null` reste
    // `null` jusqu'à l'écran.
    payerFirstName: j['payerFirstName'] as String?,
    payerLastName: j['payerLastName'] as String?,
    payerMiddleName: j['payerMiddleName'] as String?,
    payerPhoneNumber: j['payerPhoneNumber'] as String?,
    status: j['status'] as String?,
    receiptId: j['receiptId'] as String?,
    collectedById: j['collectedById'] as String?,
    collectedByName: j['collectedByName'] as String?,
    cancelledAt: j['cancelledAt'] as String?,
    replacesPaymentId: j['replacesPaymentId'] as String?,
    // `cancelledByName` au contrat livré (V144) ; `cancelledBy` était le nom
    // du plan, gardé en repli le temps qu'aucun serveur ne l'envoie plus.
    cancelledBy: j['cancelledByName'] as String? ?? j['cancelledBy'] as String?,
    cancellationReason: j['cancellationReason'] as String?,
    cancellationReasonCode: j['cancellationReasonCode'] as String?,
    cancellationCashMoved: j['cancellationCashMoved'] as bool?,
    possibleDuplicateOf: j['possibleDuplicateOf'] as String?,
    duplicateSignalKnown: j.containsKey('possibleDuplicateOf'),
    payerRelationship: _text(j['payerRelationship']),
    mobileMoneyOperator: _text(j['mobileMoneyOperator']),
    externalReference: _text(j['externalReference']),
    changeGiven: _changeGivenOf(j['changeGiven']),
  );

  PaymentLocalModel toLocalModel(int now) => PaymentLocalModel(
    id: id,
    clientUuid: id,
    studentId: studentId,
    academicYearId: academicYearId,
    method: method ?? 'CASH',
    paidAt: paidAt,
    payerFirstName: payerFirstName,
    payerLastName: payerLastName,
    payerMiddleName: payerMiddleName,
    payerPhoneNumber: payerPhoneNumber,
    status: status,
    receiptId: receiptId,
    collectedById: collectedById,
    collectedByName: collectedByName,
    syncStatus: 'SYNCED',
    syncedAt: now,
    updatedAt: now,
    cancelledAt: EpochIsoHelper.tryToEpochMs(cancelledAt),
    replacesPaymentId: replacesPaymentId,
    cancelledByName: cancelledBy,
    cancellationReason: cancellationReason,
    cancellationReasonCode: cancellationReasonCode,
    cancellationCashMoved: cancellationCashMoved,
    possibleDuplicateOf: possibleDuplicateOf,
    duplicateSignalKnown: duplicateSignalKnown,
    payerRelationship: payerRelationship,
    mobileMoneyOperator: mobileMoneyOperator,
    externalReference: externalReference,
    changeLines: changeGiven,
  );
}

// ── Pull KEYSET (contrat openapi_billing_sync, ADR-008/009) ──────────────────
// Enveloppe de pagination opaque partagée avec l'Inscription (KeysetPageEnvelope
// / KeysetPageDto) : `nextCursor`/`nextWatermark` base64url renvoyés VERBATIM
// sur l'unique paramètre `cursor`, jamais décodés ni recalculés.

/// Page keyset des créances élèves (`GET /api/v1/sync/student-charges`).
class StudentChargePageDto implements KeysetPageDto<StudentChargeDto> {
  @override
  final List<StudentChargeDto> items;
  @override
  final KeysetPageEnvelope page;

  const StudentChargePageDto({required this.items, required this.page});

  factory StudentChargePageDto.fromJson(Map<String, dynamic> j) =>
      StudentChargePageDto(
        items: _lenientList(j['items'], StudentChargeDto.fromJson),
        page: KeysetPageEnvelope.fromJson(j),
      );
}

/// Allocation NESTED du pull paiements (schéma minimal `PaymentDelta.allocations`
/// : `id, studentChargeId?, feeCode, studentChargeLabel, amountInCents,
/// currency`) — seul `paymentId` reste implicite, l'allocation étant imbriquée
/// dans son versement.
///
/// **Chaque imputation porte sa propre devise, toujours présente** : elle solde
/// une créance, donc elle en tient exactement une, et la colonne est NOT NULL
/// depuis la création de la table côté serveur. C'est ce qui permet de
/// reconstruire le total par devise du versement **sans faire confiance à
/// `amounts`** — et ce qui a rendu possible de retirer le montant scalaire de
/// `payments`.
///
/// Elle était auparavant reprise du paiement parent : faux dès qu'un versement
/// en porte deux, toutes les imputations héritant de la première.
class PaymentPullAllocationDto {
  final String id;
  final String? studentChargeId;
  final String feeCode;
  final String studentChargeLabel;
  final int amountInCents;
  final String currency;

  /// Présent sur une ligne de transfert d'une correction de niveau (lot F du
  /// back) ; son montant peut alors être négatif.
  final String? levelCorrectionId;

  /// La révision du barème qui a posé cette ligne de report, et le
  /// remboursement à faire qui en reçoit la part (Finances v2, §1.6).
  final String? revisionId;
  final String? refundDueId;

  const PaymentPullAllocationDto({
    required this.id,
    this.studentChargeId,
    required this.feeCode,
    required this.studentChargeLabel,
    required this.amountInCents,
    required this.currency,
    this.levelCorrectionId,
    this.revisionId,
    this.refundDueId,
  });

  factory PaymentPullAllocationDto.fromJson(Map<String, dynamic> j) =>
      PaymentPullAllocationDto(
        id: j['id'] as String,
        studentChargeId: j['studentChargeId'] as String?,
        feeCode: j['feeCode'] as String,
        // Le contrat le déclare requis ; le repli sur le `feeCode` reste, parce
        // qu'un delta scellé avant l'évolution peut encore descendre.
        studentChargeLabel:
            (j['studentChargeLabel'] as String?) ?? j['feeCode'] as String,
        amountInCents: (j['amountInCents'] as num).toInt(),
        currency: (j['currency'] as String?) ?? '',
        levelCorrectionId: j['levelCorrectionId'] as String?,
        revisionId: j['revisionId'] as String?,
        refundDueId: j['refundDueId'] as String?,
      );

  PaymentAllocationLocalModel toLocalModel({required String paymentId}) =>
      PaymentAllocationLocalModel(
        id: id,
        clientUuid: id,
        paymentId: paymentId,
        studentChargeId: studentChargeId,
        feeCode: feeCode,
        studentChargeLabel: studentChargeLabel,
        amountInCents: amountInCents,
        currency: currency,
        levelCorrectionId: levelCorrectionId,
        revisionId: revisionId,
        refundDueId: refundDueId,
      );
}

/// Item du pull paiements : un paiement (autoritaire, SYNCED) + ses allocations.
class PaymentDeltaDto {
  final PaymentDto payment;
  final List<PaymentPullAllocationDto> allocations;

  /// Ce qui est réellement **entré dans le tiroir**, une entrée par devise
  /// reçue.
  ///
  /// Les imputations disent ce que le versement a **éteint**, en devise de
  /// créance ; celles-ci disent ce qui a été **perçu**. Sans elles, le second
  /// poste voit un versement de 50 USD sans aucun moyen de savoir qu'il a été
  /// encaissé en francs — et son tiroir local dérive de celui du serveur, la
  /// dérive même que ce flux existe pour borner.
  ///
  /// Vides sur un versement d'avant l'alignement du contrat : le poste retombe
  /// alors sur l'identité écrite par le backfill de la v41, jamais sur une
  /// lecture des imputations.
  final List<PaymentPullTenderDto> tenders;

  const PaymentDeltaDto({
    required this.payment,
    required this.allocations,
    this.tenders = const [],
  });

  factory PaymentDeltaDto.fromJson(Map<String, dynamic> j) => PaymentDeltaDto(
    payment: PaymentDto.fromJson(j),
    allocations: (j['allocations'] as List<dynamic>? ?? const [])
        .map(
          (e) => PaymentPullAllocationDto.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    tenders: [
      for (final raw in (j['tenders'] as List<dynamic>? ?? const []))
        if (raw is Map<String, dynamic>) PaymentPullTenderDto.fromJson(raw),
    ],
  );

  List<PaymentAllocationLocalModel> allocationModels() =>
      allocations.map((a) => a.toLocalModel(paymentId: payment.id)).toList();

  List<PaymentTenderLocalModel> tenderModels() =>
      tenders.map((t) => t.toLocalModel(paymentId: payment.id)).toList();
}

/// Une ligne d'encaissement, telle qu'elle redescend.
///
/// **Aucun lien vers une imputation**, comme en base : le payeur a posé une
/// somme, pas un billet par poste. La correspondance se dérive du taux, elle ne
/// se transporte pas.
class PaymentPullTenderDto {
  final String id;

  /// Le **net conservé**, jamais le montant présenté.
  final int amountInCents;

  final String currency;

  /// Le taux appliqué, en **décimal** sur le fil. `null` vaut 1.
  final double? rate;

  /// La devise de la **créance** réglée. `null` vaut [currency].
  final String? pivotCurrency;

  /// La journée de caisse de la ligne (`yyyy-MM-dd`), `null` hors caisse —
  /// et [cashDayKnown] dit si le serveur l'a écrite du tout (audit FAC-05).
  final String? cashDay;
  final bool? afterClosure;
  final bool cashDayKnown;

  /// L'arrondi déclaré du guichet v2, en centimes de francs ; `0` absent.
  final int roundingInCents;

  /// Le taux exact, quand six décimales ne le tiennent pas (taux inverse du
  /// guichet v2, avenant A2) ; `null` sinon.
  final String? rateText;

  const PaymentPullTenderDto({
    required this.id,
    required this.amountInCents,
    required this.currency,
    this.rate,
    this.pivotCurrency,
    this.cashDay,
    this.afterClosure,
    this.cashDayKnown = false,
    this.roundingInCents = 0,
    this.rateText,
  });

  static String? _exactRateOf(Object? value) {
    final rate = DecimalRate.fromWire(value);
    return rate == null || !rate.isPositive || rate.fitsMicros
        ? null
        : rate.toDecimalString();
  }

  /// Lecture **tolérante** : refuser une ligne mal formée ferait perdre le
  /// versement entier au pull, alors qu'il est déjà encaissé et déjà imprimé.
  factory PaymentPullTenderDto.fromJson(Map<String, dynamic> j) =>
      PaymentPullTenderDto(
        id: (j['id'] as String?) ?? '',
        amountInCents: (j['amountInCents'] as num?)?.toInt() ?? 0,
        currency: (j['currency'] as String?) ?? '',
        rate: switch (j['rate']) {
          final num value => value.toDouble(),
          final String text => double.tryParse(text),
          _ => null,
        },
        pivotCurrency: j['pivotCurrency'] as String?,
        roundingInCents: (j['roundingInCents'] as num?)?.toInt() ?? 0,
        rateText: _exactRateOf(j['rate']),
        // Le serveur écrit la clé même nulle (ligne hors caisse) : sa
        // présence seule dit que la journée est connue.
        cashDay: j['cashDay'] as String?,
        afterClosure: j['afterClosure'] as bool?,
        cashDayKnown: j.containsKey('cashDay'),
      );

  PaymentTenderLocalModel toLocalModel({required String paymentId}) {
    final value = rate;
    return PaymentTenderLocalModel(
      id: id,
      // Le versement descendu porte l'identifiant SERVEUR : c'est lui qui fait
      // foi ici, il n'y a pas d'uuid client à remapper.
      clientUuid: id,
      paymentId: paymentId,
      amountInCents: amountInCents,
      currency: currency,
      // Un taux absent, nul ou négatif vaut l'identité : il diviserait ou
      // inverserait de l'argent.
      rateMicros: (value == null || value <= 0)
          ? ExchangeRate.scale
          : (value * ExchangeRate.scale).round(),
      pivotCurrency: pivotCurrency ?? currency,
      cashDay: cashDay,
      afterClosure: afterClosure,
      cashDayKnown: cashDayKnown,
      roundingInCents: roundingInCents,
      rateText: rateText,
    );
  }
}

/// Page keyset des paiements (`GET /api/v1/sync/payments`).
class PaymentPageDto implements KeysetPageDto<PaymentDeltaDto> {
  @override
  final List<PaymentDeltaDto> items;
  @override
  final KeysetPageEnvelope page;

  const PaymentPageDto({required this.items, required this.page});

  factory PaymentPageDto.fromJson(Map<String, dynamic> j) => PaymentPageDto(
    items: _lenientList(j['items'], PaymentDeltaDto.fromJson),
    page: KeysetPageEnvelope.fromJson(j),
  );
}
