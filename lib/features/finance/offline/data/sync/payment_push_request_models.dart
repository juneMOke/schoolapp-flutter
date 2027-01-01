// Requête du PUSH de l'agrégat paiement — miroir strict de
// `openapi_billing_sync.yaml` 1.1.0 §PaymentAggregateRequest
// (`POST /api/v1/sync/payments`).
//
// Forme IMBRIQUÉE : `{payment: {…}, allocations: [{…}]}`. `payment.id` est un
// uuid CLIENT honoré — **clé d'idempotence money-grade** (`ON CONFLICT (id) DO
// NOTHING`) : un rejeu après coupure ne compte JAMAIS l'argent deux fois.
// Centimes `int`, jamais de flottant.

import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/decimal_rate.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

/// Une imputation du versement sur une créance (spec `PaymentAllocationInput`).
class PaymentAllocationInput {
  /// uuid client honoré (idempotence fine de l'allocation).
  final String id;

  /// Créance visée : id réel, id **provisoire** (créance générée localement pour
  /// un élève inscrit offline → le serveur remappe par clé métier), ou `null` =
  /// « créance pas encore matérialisée côté client » → remap.
  ///
  /// Ce n'est **PAS** une ligne d'avance/crédit (décision D) : le trop-perçu est
  /// détecté serveur après recompute et signalé via `overpayment`, jamais porté
  /// par une allocation.
  final String? studentChargeId;

  /// Ligne de grille visée. **Facultatif au contrat, et de bien meilleure
  /// autorité que [studentChargeId]** : un tarif vient toujours du référentiel
  /// servi par le serveur, il ne peut donc jamais être provisoire — même quand
  /// la créance qu'il porte a été fabriquée hors ligne.
  ///
  /// C'est lui qui départage deux créances d'une même nature depuis qu'un niveau
  /// peut en porter plusieurs (un minerval en sept tranches, des frais d'examen
  /// en trois). Sans lui, le serveur ne devine pas : il refuse
  /// (`AMBIGUOUS_FEE_CODE`) plutôt que d'imputer au hasard de l'argent
  /// réellement reçu — le décalage ne se verrait qu'au relevé du parent.
  ///
  /// ⚠️ Il ne remplace pas [feeCode], il le **précise** : le serveur ne
  /// verrouille comme candidates que les créances portant les `feeCode` de ce
  /// payload. Un tarif juste accompagné d'une nature fausse ne trouve rien et
  /// retombe sur le même refus. Les deux sortent de la MÊME créance.
  ///
  /// `null` reste légitime : créance *ad hoc*, hors grille.
  final String? feeTariffId;

  /// Poste — **clé de remap serveur** (INSCRIPTION, MINERVAL_T1, …), et repli
  /// quand aucun tarif n'est désigné.
  final String feeCode;
  final String studentChargeLabel;
  final int amountInCents;
  final String currency;

  const PaymentAllocationInput({
    required this.id,
    this.studentChargeId,
    this.feeTariffId,
    required this.feeCode,
    required this.studentChargeLabel,
    required this.amountInCents,
    required this.currency,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'studentChargeId': studentChargeId,
    if (feeTariffId != null) 'feeTariffId': feeTariffId,
    'feeCode': feeCode,
    'studentChargeLabel': studentChargeLabel,
    'amountInCents': amountInCents,
    'currency': currency,
  };

  /// Le tarif se lit en `String?` : les payloads figés **avant** son
  /// introduction n'en portent pas, et les refuser ici les ferait basculer en
  /// `failed` — issue TERMINALE de l'outbox, sur du cash déjà encaissé et un
  /// reçu déjà imprimé. Même règle que `payerPhoneNumber` et que les trois
  /// formes de `amounts`.
  factory PaymentAllocationInput.fromJson(Map<String, dynamic> j) =>
      PaymentAllocationInput(
        id: j['id'] as String,
        studentChargeId: j['studentChargeId'] as String?,
        feeTariffId: j['feeTariffId'] as String?,
        feeCode: j['feeCode'] as String,
        studentChargeLabel: (j['studentChargeLabel'] as String?) ?? '',
        amountInCents: (j['amountInCents'] as num).toInt(),
        currency: j['currency'] as String,
      );
}

/// Ce qui est réellement entré dans le TIROIR (spec `TenderInput`), une entrée
/// par couple (devise reçue, devise de créance).
///
/// Le complémentaire de [PaymentAllocationInput] : l'imputation dit ce que le
/// versement a ÉTEINT, en devise de créance ; celle-ci dit ce qui a été PERÇU,
/// en devise reçue. Tant que l'école n'encaissait que la devise de fixation de
/// ses frais, les deux se confondaient — elles cessent de se confondre dès qu'un
/// parent règle 50 $ en posant 115 000 FC.
///
/// **Ne pas l'émettre n'est pas neutre.** Le serveur ne refuse pas un versement
/// muet : il écrit l'identité — perçu = imputé, taux 1 — c'est-à-dire qu'il
/// consigne des DOLLARS dans un tiroir qui n'a vu que des francs. La caisse du
/// jour, le contrôle de divergence de taux et le second poste lisent alors tous
/// la même chose, et elle est fausse.
class PaymentTenderInput {
  /// uuid client honoré, comme celui de l'allocation.
  ///
  /// **Requis pour que le rejeu ne duplique rien**, et pas seulement côté
  /// serveur : le pull redescend les lignes d'encaissement par leur id, et une
  /// ligne écrite sous un id inventé par le serveur s'INSÈRE à côté de la nôtre
  /// au lieu de la corriger. Le versement se relit alors avec deux fois ce qui
  /// est entré dans le tiroir — et le ticket, qui somme cette table, l'imprime.
  final String id;

  /// Le **net conservé**, jamais le montant présenté : 120 000 tendus,
  /// 5 000 rendus, on écrit 115 000.
  final int amountInCents;

  /// La devise réellement tendue.
  final String currency;

  /// Le taux de guichet **gelé**, en micro-unités — convention LOCALE, qui ne
  /// voyage pas telle quelle (cf. [toJson]).
  final int rateMicros;

  /// La devise de la **créance** que cette ligne éteint.
  final String pivotCurrency;

  /// L'arrondi déclaré du guichet v2, en centimes de **francs** (avenant
  /// A1). Omis du fil à `0` : le serveur lit l'absence comme `0`, et un
  /// versement d'avant la v2 part ainsi octet pour octet comme avant.
  final int roundingInCents;

  /// Le taux exact en décimal (taux inverse à 12 décimales, avenant A2), qui
  /// prime sur [rateMicros] quand il est posé.
  final String? rateText;

  const PaymentTenderInput({
    required this.id,
    required this.amountInCents,
    required this.currency,
    this.rateMicros = ExchangeRate.scale,
    required this.pivotCurrency,
    this.roundingInCents = 0,
    this.rateText,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
    if (id.isNotEmpty) 'id': id,
    'amountInCents': amountInCents,
    'currency': currency,
    // Le taux en décimal : les micro-unités sont une convention locale, elles
    // ne voyagent pas. Émis TOUJOURS, même à 1 — c'est le chiffre imprimé sur
    // le papier remis au parent, il ne se re-résout pas.
    //
    // Le taux exact part en CHAÎNE (`« 0.000350877193 »`) : le serveur le lit
    // en `BigDecimal`, sans passer par un flottant. Sans lui, le nombre de la
    // v1 (six décimales au plus), inchangé pour ne rien changer au fil d'un
    // versement d'avant la v2.
    'rate': rateText ?? rateMicros / ExchangeRate.scale,
    'pivotCurrency': pivotCurrency,
    if (roundingInCents != 0) 'roundingInCents': roundingInCents,
  };

  /// Relit une ligne d'un payload d'outbox, **sans jamais échouer**.
  ///
  /// `rate` absent vaut 1 et `pivotCurrency` absent vaut la devise reçue :
  /// c'est l'identité, et c'est exactement ce que valait tout encaissement
  /// avant ce champ. Refuser ici ferait basculer l'entrée en `failed` — issue
  /// TERMINALE de l'outbox, sur du cash déjà encaissé et un reçu déjà imprimé.
  factory PaymentTenderInput.fromJson(Map<String, dynamic> j) {
    final currency = CurrencyCode.normalize((j['currency'] as String?) ?? '');
    final pivot = CurrencyCode.normalize((j['pivotCurrency'] as String?) ?? '');
    // Nombre (v1) ou chaîne (taux exact du guichet v2) : les deux se relisent.
    final raw = j['rate'];
    final exact = raw is String ? DecimalRate.tryParse(raw) : null;
    final rate = raw is num ? raw.toDouble() : null;
    final micros = exact != null
        ? exact.roundedMicros
        : rate == null
        ? ExchangeRate.scale
        : (rate * ExchangeRate.scale).round();
    return PaymentTenderInput(
      id: (j['id'] as String?) ?? '',
      amountInCents: (j['amountInCents'] as num?)?.toInt() ?? 0,
      currency: currency,
      rateMicros: micros <= 0 ? ExchangeRate.scale : micros,
      pivotCurrency: pivot.isEmpty ? currency : pivot,
      roundingInCents: (j['roundingInCents'] as num?)?.toInt() ?? 0,
      rateText: exact?.toDecimalString(),
    );
  }
}

/// L'encaissement lui-même (spec `PaymentInput`).
class PaymentInput {
  /// uuid CLIENT = id serveur honoré (clé d'idempotence money-grade).
  final String id;
  final String studentId;
  final String? academicYearId;
  final String? classroomId;

  /// Ce qui est encaissé, **une entrée par devise**.
  ///
  /// Le serveur vérifie l'égalité avec les imputations **devise par devise**
  /// (422 `ALLOCATION_SUM_MISMATCH`) : un total juste globalement mais mal
  /// réparti est refusé. Ne jamais additionner deux entrées.
  final MoneyBag amounts;

  /// Ce qui est entré dans le TIROIR, une entrée par couple (devise reçue,
  /// pivot) — cf. [PaymentTenderInput].
  ///
  /// Vide **uniquement** pour un payload figé par une version antérieure : le
  /// chemin d'écriture en pose toujours, l'identité comprise. Le serveur
  /// retombe alors sur l'identité, ce qui était exactement vrai de ce
  /// versement-là.
  final List<PaymentTenderInput> tenders;

  final String? method; // 'CASH'…
  final String? details;
  final String? payerFirstName;
  final String? payerLastName;
  final String? payerMiddleName;

  /// Numéro E.164 du payeur (v28). Nullable dans le contrat bien que la saisie
  /// l'exige : l'outbox peut encore porter un versement mis en file par une
  /// version ANTÉRIEURE de l'app, qui n'en avait aucun. Le refuser ici
  /// bloquerait définitivement de l'argent déjà encaissé, reçu déjà imprimé.
  final String? payerPhoneNumber;
  final String? externalReference;

  /// Heure **métier** de l'encaissement (ISO-8601) — peut être antérieure au
  /// push (ADR-008).
  final String paidAt;

  /// L'identifiant d'installation de la tablette qui a encaissé : le serveur
  /// s'en sert pour reconnaître un doublon entre deux tablettes (audit
  /// FAC-11). Facultatif — un serveur plus ancien l'ignore.
  final String? deviceId;

  /// Le numéro du carnet imprimé sur le ticket, en entier (FAC-01).
  final String? receiptNumber;

  /// L'opérateur d'un mobile money (`MPESA`, `ORANGE_MONEY`, `AIRTEL_MONEY`),
  /// guichet v2 §2.5. Omis du fil quand il est nul.
  final String? mobileMoneyOperator;

  /// Le lien du payeur avec l'élève (`RelationshipTypeDto`, `SIBLING`
  /// compris), §2.3. Omis du fil quand il est nul.
  final String? payerRelationship;

  /// La monnaie rendue en francs d'une conversion (§2.2 B, au plus une
  /// entrée). Omise du fil quand elle est vide : un versement d'avant la v2
  /// part tel qu'avant.
  final List<Money> changeGiven;

  const PaymentInput({
    required this.id,
    required this.studentId,
    this.academicYearId,
    this.classroomId,
    required this.amounts,
    this.tenders = const [],
    this.method,
    this.details,
    this.payerFirstName,
    this.payerLastName,
    this.payerMiddleName,
    this.payerPhoneNumber,
    this.externalReference,
    required this.paidAt,
    this.deviceId,
    this.receiptNumber,
    this.mobileMoneyOperator,
    this.payerRelationship,
    this.changeGiven = const [],
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'studentId': studentId,
    'academicYearId': academicYearId,
    'classroomId': classroomId,
    'amounts': [
      for (final amount in amounts.entries)
        {'amountInCents': amount.amountInCents, 'currency': amount.currency},
    ],
    // Omis quand il n'y a rien à dire — le serveur écrit alors l'identité.
    // Une liste VIDE sur le fil dirait « rien n'est entré » sur un versement
    // encaissé. Les lignes non positives sont écartées : le serveur les refuse
    // (`@Positive`) et un 422 est TERMINAL pour de l'argent déjà pris.
    if (_declarableTenders.isNotEmpty)
      'tenders': [for (final tender in _declarableTenders) tender.toJson()],
    'method': method ?? 'CASH',
    'details': details,
    'payerFirstName': payerFirstName,
    'payerLastName': payerLastName,
    'payerMiddleName': payerMiddleName,
    'payerPhoneNumber': payerPhoneNumber,
    'externalReference': externalReference,
    'paidAt': paidAt,
    if (deviceId != null && deviceId!.isNotEmpty) 'deviceId': deviceId,
    if (receiptNumber != null && receiptNumber!.isNotEmpty)
      'receiptNumber': receiptNumber,
    'mobileMoneyOperator': ?mobileMoneyOperator,
    'payerRelationship': ?payerRelationship,
    if (changeGiven.isNotEmpty)
      'changeGiven': [
        for (final money in changeGiven)
          {'amountInCents': money.amountInCents, 'currency': money.currency},
      ],
  };

  factory PaymentInput.fromJson(Map<String, dynamic> j) => PaymentInput(
    id: j['id'] as String,
    studentId: j['studentId'] as String,
    academicYearId: j['academicYearId'] as String?,
    classroomId: j['classroomId'] as String?,
    amounts: _amountsOf(j),
    tenders: _tendersOf(j),
    method: j['method'] as String?,
    details: j['details'] as String?,
    payerFirstName: j['payerFirstName'] as String?,
    payerLastName: j['payerLastName'] as String?,
    payerMiddleName: j['payerMiddleName'] as String?,
    payerPhoneNumber: j['payerPhoneNumber'] as String?,
    externalReference: j['externalReference'] as String?,
    paidAt: j['paidAt'] as String,
    deviceId: j['deviceId'] as String?,
    receiptNumber: j['receiptNumber'] as String?,
    mobileMoneyOperator: j['mobileMoneyOperator'] as String?,
    payerRelationship: j['payerRelationship'] as String?,
    changeGiven: _changeGivenOf(j),
  );

  /// Relit le rendu d'un payload d'outbox, **sans jamais échouer** : absent
  /// sur tout versement d'avant la v2.
  static List<Money> _changeGivenOf(Map<String, dynamic> j) {
    final raw = j['changeGiven'];
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map<String, dynamic> &&
            entry['amountInCents'] is num &&
            entry['currency'] is String)
          Money.parse(
            (entry['amountInCents'] as num).toInt(),
            entry['currency'] as String,
          ),
    ];
  }

  List<PaymentTenderInput> get _declarableTenders =>
      tenders.where((tender) => tender.amountInCents > 0).toList();

  /// Relit les lignes d'encaissement d'un payload d'outbox, **sans jamais
  /// échouer**.
  ///
  /// Absentes sur tout versement mis en file avant ce champ : le serveur écrira
  /// l'identité pour lui, comme il le faisait déjà. Les refuser ici les ferait
  /// basculer en `failed` — issue terminale, sur du cash déjà encaissé.
  static List<PaymentTenderInput> _tendersOf(Map<String, dynamic> j) {
    final raw = j['tenders'];
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map<String, dynamic>) PaymentTenderInput.fromJson(entry),
    ];
  }

  /// Relit les montants d'un payload d'outbox, **quelle que soit sa forme**.
  ///
  /// C'est la TROISIÈME forme que ce parseur doit tolérer, et pour la même
  /// raison que les deux premières : une tablette mise à jour hors ligne porte
  /// encore en file des versements écrits par la version précédente, avec un
  /// `amountInCents` scalaire. Les refuser ici les ferait basculer en `failed`
  /// — issue TERMINALE de l'outbox : le cash encaissé au guichet, reçu déjà
  /// imprimé, ne remonterait JAMAIS et l'élève resterait débiteur.
  ///
  /// Le repli est conservé tant que des tablettes peuvent porter des versements
  /// d'avant la bascule.
  static MoneyBag _amountsOf(Map<String, dynamic> j) {
    final raw = j['amounts'];
    if (raw is List) {
      return MoneyBag.of([
        for (final entry in raw)
          if (entry is Map<String, dynamic>)
            Money.parse(
              (entry['amountInCents'] as num?)?.toInt() ?? 0,
              (entry['currency'] as String?) ?? '',
            ),
      ]);
    }
    // Forme scalaire — payload figé avant la bascule multi-devise.
    final cents = (j['amountInCents'] as num?)?.toInt();
    if (cents == null) return MoneyBag.empty;
    return MoneyBag.from(Money.parse(cents, (j['currency'] as String?) ?? ''));
  }
}

/// L'agrégat complet poussé en UN seul appel (spec `PaymentAggregateRequest`).
class PaymentAggregateRequest {
  final PaymentInput payment;

  /// Répartition du versement (au moins une ligne — `minItems: 1`).
  final List<PaymentAllocationInput> allocations;

  /// Uid de l'auteur (ADR-010 D-05), figé à la saisie. Le serveur (garde A3)
  /// rejette 403 si `authorId ≠ uid` du JWT. `null` = session héritée sans uid.
  final String? authorId;

  const PaymentAggregateRequest({
    required this.payment,
    required this.allocations,
    this.authorId,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
    if (authorId != null) 'authorId': authorId,
    'payment': payment.toJson(),
    'allocations': allocations.map((a) => a.toJson()).toList(),
  };

  /// Tolère les DEUX formes, car ce parseur relit des payloads d'outbox écrits
  /// par une version ANTÉRIEURE de l'app :
  ///  - **imbriquée** `{payment: {…}, allocations: […]}` — contrat 1.1.0 ;
  ///  - **à plat** `{id, studentId, …, allocations: […]}` — ancien
  ///    `CreatePaymentRequest`, encore en attente dans l'outbox d'une tablette
  ///    mise à jour hors-ligne.
  ///
  /// Sans ce repli, l'ancien payload lèverait au parse → `failed` (issue
  /// TERMINALE de l'outbox) : le cash encaissé au guichet, reçu déjà imprimé, ne
  /// remonterait JAMAIS et l'élève resterait débiteur. Le repli est conservé
  /// tant que des tablettes peuvent porter des paiements pré-migration.
  factory PaymentAggregateRequest.fromJson(Map<String, dynamic> j) {
    final nested = j['payment'];
    final source = nested is Map<String, dynamic> ? nested : j;
    return PaymentAggregateRequest(
      authorId: j['authorId'] as String?,
      payment: PaymentInput.fromJson(source),
      allocations: (j['allocations'] as List<dynamic>? ?? const [])
          .map(
            (e) => PaymentAllocationInput.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
