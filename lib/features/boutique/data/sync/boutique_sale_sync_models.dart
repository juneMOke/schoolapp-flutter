/// Contrat de push d'une vente boutique — miroir de `openApi.yaml`
/// (`POST /api/v1/sync/boutique/sales`).
///
/// **Tout est en cents.** Un `double` qui traverserait cette couche finirait par
/// arrondir de l'argent, et le serveur vérifie l'arithmétique au centime :
/// `lineTotalInCents == unitPriceInCents × quantity`, et
/// `amounts` == Σ `lineTotalInCents` **devise par devise**. Un écart rend
/// `INCONSISTENT_TOTAL` — sur une vente déjà encaissée.
library;

import 'package:school_app_flutter/features/boutique/data/sync/shop_change_given.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/decimal_rate.dart';
import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_stock_sync_models.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/documents/domain/receipt_emission_day.dart';
import 'package:school_app_flutter/features/documents/domain/receipt_verification_url.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/tender_composition.dart';

/// La vente elle-même.
class BoutiqueSaleInput {
  /// uuid **client**, honoré par le serveur : la clé d'idempotence money-grade.
  /// Un rejeu après coupure ne compte jamais l'argent deux fois.
  final String id;

  /// Doit être une année **de cette école** : le serveur rend
  /// `UNKNOWN_ACADEMIC_YEAR` sinon — une année étrangère créerait une séquence
  /// éditique fantôme et rendrait la vente invisible au pull.
  final String academicYearId;

  /// **Facultatif comme les deux autres** (V114 serveur). Le triplet entier
  /// peut être omis : la vente est alors ANONYME, et son reçu n'imprime aucun
  /// bloc payeur plutôt qu'un nom que personne n'a donné. Une vente au comptant
  /// remet sa contrepartie sur-le-champ — aucune dette à rattacher, personne à
  /// recontacter — et exiger un nom pour encaisser un cahier faisait taper
  /// « X » au guichet : un champ rempli qui ne désigne personne.
  final String? payerLastName;

  final String? payerFirstName;
  final String? payerMiddleName;

  /// Optionnel et sans contrainte de format : le serveur normalise au mieux et
  /// n'échoue jamais dessus.
  final String? payerPhoneNumber;

  /// Ce qui a été encaissé comptant, **une entrée par devise**.
  ///
  /// Un même panier règle 450,00 $ d'uniformes et 90 000 FC de manuels : c'est
  /// un acte de caisse, donc une vente et un reçu — pas deux. Le serveur
  /// contrôle que ces montants sont bien la somme des lignes **devise par
  /// devise** (422 `INCONSISTENT_TOTAL`). Ne jamais additionner deux entrées.
  ///
  /// Une devise dont les lignes totalisent zéro — un article offert — n'a pas à
  /// y figurer.
  final MoneyBag amounts;

  /// Ce qui est réellement **entré dans le tiroir**, une entrée par devise
  /// reçue.
  ///
  /// **Facultatif au contrat** : absent, le serveur écrit l'identité — perçu =
  /// vendu, taux 1 — depuis les lignes. Un poste d'un build antérieur continue
  /// donc de vendre, et sa vente n'est jamais refusée pour ce champ.
  ///
  /// On l'envoie quand même, toujours : le repli serveur annoncerait des dollars
  /// sur une journée où le tiroir n'a vu que des francs.
  final List<TenderDraft> tenders;

  /// La monnaie rendue en francs, en centimes ; `null` : aucune.
  final int? changeGivenInCents;

  /// Heure **métier** de la vente, potentiellement bien antérieure au push.
  /// Clampée sur l'horloge serveur, et jamais un curseur de synchro.
  final String soldAt;

  /// `2` : la vente porte ses lignes identifiées, ses remises et ses arrondis
  /// (Boutique v2, contrat §3.1). `null` : vente figée par une version d'avant,
  /// envoyée selon les règles v1.
  final int? saleContract;

  /// L'heure de CET envoi : le serveur en déduit l'heure de la vente malgré
  /// une horloge décalée. Posée à chaque tentative, jamais figée.
  final String? sentAt;

  static const int contractV2 = 2;

  bool get isV2 => (saleContract ?? 0) >= contractV2;

  BoutiqueSaleInput withSentAt(String value) => BoutiqueSaleInput(
    id: id,
    academicYearId: academicYearId,
    payerLastName: payerLastName,
    payerFirstName: payerFirstName,
    payerMiddleName: payerMiddleName,
    payerPhoneNumber: payerPhoneNumber,
    amounts: amounts,
    tenders: tenders,
    changeGivenInCents: changeGivenInCents,
    soldAt: soldAt,
    saleContract: saleContract,
    sentAt: value,
  );

  const BoutiqueSaleInput({
    required this.id,
    required this.academicYearId,
    this.payerLastName,
    this.payerFirstName,
    this.payerMiddleName,
    this.payerPhoneNumber,
    required this.amounts,
    this.tenders = const [],
    this.changeGivenInCents,
    required this.soldAt,
    this.saleContract,
    this.sentAt,
  });

  /// ⚠️ **Aucun `payerName` sur le fil** : le nom composé est *dérivé serveur*
  /// depuis ce triplet. En envoyer un le ferait ignorer, et laisserait croire
  /// que le client décide de ce qui s'imprime.
  Map<String, dynamic> toJson() => {
    'id': id,
    'academicYearId': academicYearId,
    if (payerLastName != null && payerLastName!.isNotEmpty)
      'payerLastName': payerLastName,
    if (payerFirstName != null && payerFirstName!.isNotEmpty)
      'payerFirstName': payerFirstName,
    if (payerMiddleName != null && payerMiddleName!.isNotEmpty)
      'payerMiddleName': payerMiddleName,
    if (payerPhoneNumber != null && payerPhoneNumber!.isNotEmpty)
      'payerPhoneNumber': payerPhoneNumber,
    'amounts': [
      for (final amount in amounts.entries)
        {'amountInCents': amount.amountInCents, 'currency': amount.currency},
    ],
    // Une liste vide sur le fil dirait « rien n'est entré » sur une vente
    // encaissée : la clé s'omet plutôt.
    //
    // ⚠️ **Se taire n'est plus neutre** depuis le contrat du 2026-09-04. Le
    // serveur écrit toujours l'identité pour un acte muet, mais il la marque
    // désormais `DERIVED` — un postulat, et non un constat de comptoir — et
    // chaque acte silencieux produit une ligne d'arbitrage
    // `TENDER_UNDECLARED` dans les écoles qui publient un taux de guichet.
    // `tendersFor` compose donc au moins l'identité pour toute vente non
    // vide : ce garde-fou ne couvre plus qu'un panier sans aucune ligne.
    if (tenders.isNotEmpty)
      'tenders': [
        for (final tender in tenders)
          {
            'amountInCents': tender.amountInCents,
            'currency': tender.currency,
            // Le taux en décimal, comme le `numeric(18,6)` du serveur : les
            // micro-unités sont une convention LOCALE, elles ne voyagent pas.
            // Le taux inverse part en chaîne, à douze décimales.
            'rate': tender.rateText ?? tender.rateMicros / ExchangeRate.scale,
            'pivotCurrency': tender.pivotCurrency,
            if (isV2) 'roundingInCents': tender.roundingInCents,
          },
      ],
    if (changeGivenInCents case final cents?)
      'changeGiven': [
        {'amountInCents': cents, 'currency': CurrencyCode.cdf},
      ],
    'soldAt': soldAt,
    'saleContract': ?saleContract,
    'sentAt': ?sentAt,
  };

  factory BoutiqueSaleInput.fromJson(Map<String, dynamic> j) =>
      BoutiqueSaleInput(
        id: j['id'] as String,
        academicYearId: j['academicYearId'] as String,
        payerLastName: j['payerLastName'] as String?,
        payerFirstName: j['payerFirstName'] as String?,
        payerMiddleName: j['payerMiddleName'] as String?,
        payerPhoneNumber: j['payerPhoneNumber'] as String?,
        amounts: _amountsOf(j),
        tenders: _tendersOf(j),
        changeGivenInCents: ShopChangeGiven.fromWire(j['changeGiven']),
        soldAt: j['soldAt'] as String,
        saleContract: (j['saleContract'] as num?)?.toInt(),
        sentAt: j['sentAt'] as String?,
      );

  /// Relit les lignes d'encaissement, **sans jamais échouer**.
  ///
  /// Une tablette mise à jour hors ligne porte en file des ventes écrites par la
  /// version précédente, qui n'en avaient aucune. Les refuser les ferait
  /// basculer en `failed` — issue terminale de l'outbox : l'argent encaissé,
  /// reçu déjà remis, ne remonterait jamais. Absentes, le serveur écrit
  /// l'identité, et c'est exactement ce que valait cette vente-là.
  static List<TenderDraft> _tendersOf(Map<String, dynamic> j) {
    final raw = j['tenders'];
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map<String, dynamic>)
          TenderDraft(
            amountInCents: (entry['amountInCents'] as num?)?.toInt() ?? 0,
            currency: (entry['currency'] as String?) ?? '',
            rateMicros:
                DecimalRate.fromWire(entry['rate'])?.roundedMicros ??
                ExchangeRate.scale,
            rateText: ShopChangeGiven.exactRate(entry['rate']),
            pivotCurrency:
                (entry['pivotCurrency'] as String?) ??
                (entry['currency'] as String?) ??
                '',
            roundingInCents: (entry['roundingInCents'] as num?)?.toInt() ?? 0,
          ),
    ];
  }

  /// Relit les montants **quelle que soit la forme** du payload.
  ///
  /// Une tablette mise à jour hors ligne porte encore en file des ventes
  /// écrites par la version précédente, avec un `totalInCents` scalaire. Les
  /// refuser les ferait basculer en `failed` — issue terminale de l'outbox :
  /// l'argent encaissé, reçu déjà remis, ne remonterait jamais.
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
    final cents = (j['totalInCents'] as num?)?.toInt();
    if (cents == null) return MoneyBag.empty;
    return MoneyBag.from(Money.parse(cents, (j['currency'] as String?) ?? ''));
  }
}

/// Une ligne du panier.
class BoutiqueSaleLineInput {
  /// Donné par la tablette en v2 : les remises ultérieures visent la ligne.
  final String? id;

  final int? deliveredQuantity;

  final String articleId;

  /// L'enfant, ou `null` en walk-in.
  final String? beneficiaryStudentId;

  /// Le niveau choisi au guichet. **Ignoré** par le serveur dès qu'un
  /// bénéficiaire est nommé : c'est alors l'inscription qui fait foi. On
  /// l'envoie quand même quand il existe — il reste la meilleure trace de ce
  /// qui s'est passé au guichet si la dérivation échoue.
  final String? schoolLevelId;

  /// Attribut de remise, **sans effet sur le montant** (invariant I-3).
  final String? size;

  final int quantity;

  /// Le prix **appliqué** — une revendication, pas une autorité. Le serveur
  /// l'honore (l'argent est dans le tiroir) et compare au sien pour signaler
  /// tout écart.
  final int unitPriceInCents;

  final int lineTotalInCents;

  /// La devise de CETTE ligne — c'est l'article qui est tarifé dans une unité,
  /// donc un panier peut en mêler deux.
  ///
  /// **Envoyée par le poste et enregistrée telle quelle**, jamais déduite du
  /// catalogue : la caisse vend hors ligne sur une copie qui peut précéder un
  /// changement de devise, et déduire imprimerait des dollars sur un reçu dont
  /// le tiroir contient des francs.
  ///
  /// Un écart de catalogue **ne refuse pas la vente** — l'argent est là, dans
  /// l'unité encaissée, et aucun rafraîchissement ne l'y changerait : l'écart
  /// part en anomalie. Seul un code hors de la liste close est refusé
  /// (422 `UNKNOWN_CURRENCY`), et celui-là est un bug client.
  final String currency;

  const BoutiqueSaleLineInput({
    this.id,
    this.deliveredQuantity,
    required this.articleId,
    this.beneficiaryStudentId,
    this.schoolLevelId,
    this.size,
    required this.quantity,
    required this.unitPriceInCents,
    required this.lineTotalInCents,
    required this.currency,
  });

  Map<String, dynamic> toJson() => {
    'articleId': articleId,
    'beneficiaryStudentId': beneficiaryStudentId,
    'schoolLevelId': schoolLevelId,
    'size': size,
    'quantity': quantity,
    'unitPriceInCents': unitPriceInCents,
    'lineTotalInCents': lineTotalInCents,
    'currency': currency,
    'id': ?id,
    'deliveredQuantity': ?deliveredQuantity,
  };

  factory BoutiqueSaleLineInput.fromJson(Map<String, dynamic> j) =>
      BoutiqueSaleLineInput(
        id: j['id'] as String?,
        deliveredQuantity: (j['deliveredQuantity'] as num?)?.toInt(),
        articleId: j['articleId'] as String,
        beneficiaryStudentId: j['beneficiaryStudentId'] as String?,
        schoolLevelId: j['schoolLevelId'] as String?,
        size: j['size'] as String?,
        quantity: (j['quantity'] as num).toInt(),
        unitPriceInCents: (j['unitPriceInCents'] as num).toInt(),
        // Repli vide plutôt qu'une devise inventée : une ligne figée par une
        // version antérieure n'en portait pas, et écrire « USD » à sa place
        // ferait imprimer des dollars sur un reçu qui n'en est pas.
        currency: (j['currency'] as String?) ?? '',
        lineTotalInCents: (j['lineTotalInCents'] as num).toInt(),
      );
}

/// L'agrégat poussé : la vente et son panier, en **un seul appel** — une seule
/// maille d'outbox, une seule transaction serveur.
class BoutiqueSaleRequest {
  final BoutiqueSaleInput sale;
  final List<BoutiqueSaleLineInput> lines;

  /// Auteur de la saisie (uuid serveur). Doit être **celui qui pousse**, sinon
  /// 403 : on ne pousse que son propre outbox.
  final String authorId;

  const BoutiqueSaleRequest({
    required this.sale,
    required this.lines,
    required this.authorId,
  });

  /// Prête à partir : une vente v2 dit l'heure de cet envoi.
  BoutiqueSaleRequest readyToSend(int nowMs) => sale.isV2
      ? BoutiqueSaleRequest(
          sale: sale.withSentAt(boutiqueWireInstant(nowMs)),
          lines: lines,
          authorId: authorId,
        )
      : this;

  Map<String, dynamic> toJson() => {
    'sale': sale.toJson(),
    'lines': [for (final line in lines) line.toJson()],
    'authorId': authorId,
  };

  factory BoutiqueSaleRequest.fromJson(Map<String, dynamic> j) =>
      BoutiqueSaleRequest(
        sale: BoutiqueSaleInput.fromJson(j['sale'] as Map<String, dynamic>),
        lines: [
          for (final line in (j['lines'] as List<dynamic>? ?? const []))
            BoutiqueSaleLineInput.fromJson(line as Map<String, dynamic>),
        ],
        authorId: j['authorId'] as String,
      );
}

/// Le reçu scellé rendu par l'ACK.
class SealedSaleDocument {
  final String? type;
  final String? documentNumber;
  final String? status;

  /// Jour d'émission (`YYYY-MM-DD`), lu dans `emittedAt` sans conversion de
  /// fuseau — même lecture que l'ACK d'un versement. `null` tant que le
  /// serveur ne l'envoie pas (demande D1 au back).
  final String? emittedOn;

  /// URL du QR de la pièce, écartée si absente ou douteuse. `null` tant que le
  /// serveur ne l'envoie pas (demande D1 au back).
  final String? verificationUrl;

  const SealedSaleDocument({
    this.type,
    this.documentNumber,
    this.status,
    this.emittedOn,
    this.verificationUrl,
  });

  factory SealedSaleDocument.fromJson(Map<String, dynamic> j) =>
      SealedSaleDocument(
        type: j['type'] as String?,
        documentNumber: j['documentNumber'] as String?,
        status: j['status'] as String?,
        emittedOn: ReceiptEmissionDay.fromIso(j['emittedAt']),
        verificationUrl: ReceiptVerificationUrl.normalize(j['verificationUrl']),
      );
}

/// Un écart entre le prix encaissé et celui du catalogue serveur.
///
/// **Informatif, jamais bloquant** : l'argent a été reçu, et refuser la vente
/// laisserait du cash absent des livres. Quand ce signal apparaît, il ne dit pas
/// « le caissier s'est trompé », il dit **la garantie de fraîcheur du catalogue
/// a lâché**.
class PriceDivergenceSignal {
  final String? lineId;
  final String? articleId;
  final String? articleCode;
  final int? appliedPriceInCents;
  final int? catalogPriceInCents;

  const PriceDivergenceSignal({
    this.lineId,
    this.articleId,
    this.articleCode,
    this.appliedPriceInCents,
    this.catalogPriceInCents,
  });

  factory PriceDivergenceSignal.fromJson(Map<String, dynamic> j) =>
      PriceDivergenceSignal(
        lineId: j['lineId'] as String?,
        articleId: j['articleId'] as String?,
        articleCode: j['articleCode'] as String?,
        appliedPriceInCents: (j['appliedPriceInCents'] as num?)?.toInt(),
        catalogPriceInCents: (j['catalogPriceInCents'] as num?)?.toInt(),
      );
}

/// ACK canonique d'une vente — le canal unique de réconciliation.
///
/// **Aucune créance, aucun solde, aucun reste**, à la différence de l'ACK
/// d'encaissement de frais : une vente boutique est comptant intégral, et en
/// renvoyer un champ vide laisserait croire le contraire.
class BoutiqueSaleResponse {
  final String? saleId;

  /// Identifiant d'archive du reçu.
  ///
  /// ⚠️ **Ne pas s'y fier seul** pour décider qu'un reçu est scellé : lire
  /// [documents] d'abord. Le champ a longtemps été nul sur tout 201 — un défaut
  /// serveur corrigé depuis, mais le contrat autorise toujours l'absence.
  final String? receiptDocumentId;

  final int? totalInCents;
  final String? currency;

  /// Possiblement **vide** : le scellement est best-effort et hors transaction.
  /// Un échec d'imprimerie laisse la vente enregistrée — la caisse garde son
  /// ticket provisoire et réclame le scellé plus tard.
  final List<SealedSaleDocument> documents;

  final List<PriceDivergenceSignal> divergences;

  /// L'heure retenue par le serveur (v2).
  final String? soldAt;

  /// Ce que le serveur tient pour remis, par ligne (v2).
  final Map<String, int> deliveredByLine;

  /// Le stock des produits de la vente, après elle (v2).
  final List<StockLevelDto> stockLevels;

  const BoutiqueSaleResponse({
    this.saleId,
    this.receiptDocumentId,
    this.totalInCents,
    this.currency,
    this.documents = const [],
    this.divergences = const [],
    this.soldAt,
    this.deliveredByLine = const {},
    this.stockLevels = const [],
  });

  /// Vrai si le serveur annonce un reçu scellé.
  ///
  /// `documents` fait foi ; `receiptDocumentId` ne sert qu'à le retrouver.
  bool get hasSealedReceipt => documents.isNotEmpty;

  /// Le numéro du reçu, quand il existe.
  String? get receiptNumber =>
      documents.isEmpty ? null : documents.first.documentNumber;

  /// Le jour d'émission du reçu, quand le serveur le donne.
  String? get receiptEmittedOn =>
      documents.isEmpty ? null : documents.first.emittedOn;

  /// L'URL du QR du reçu, quand le serveur la donne.
  String? get receiptVerificationUrl =>
      documents.isEmpty ? null : documents.first.verificationUrl;

  /// Parsing **tolérant** : un ACK dont la forme surprend ne doit pas faire
  /// échouer un encaissement déjà acquitté côté serveur.
  factory BoutiqueSaleResponse.fromJson(Map<String, dynamic> j) {
    final sale = j['sale'];
    final saleMap = sale is Map<String, dynamic> ? sale : const {};
    return BoutiqueSaleResponse(
      saleId: saleMap['id'] as String?,
      receiptDocumentId: saleMap['receiptDocumentId'] as String?,
      totalInCents: (saleMap['totalInCents'] as num?)?.toInt(),
      currency: saleMap['currency'] as String?,
      documents: [
        for (final doc in (j['documents'] as List<dynamic>? ?? const []))
          if (doc is Map<String, dynamic>) SealedSaleDocument.fromJson(doc),
      ],
      divergences: [
        for (final signal in (j['divergences'] as List<dynamic>? ?? const []))
          if (signal is Map<String, dynamic>)
            PriceDivergenceSignal.fromJson(signal),
      ],
      soldAt: saleMap.instant('soldAt') ?? j.instant('soldAt'),
      deliveredByLine: _deliveredOf(saleMap['lines'] ?? j['lines']),
      stockLevels: StockLevelDto.listOf(
        j['stockLevels'] ?? saleMap['stockLevels'],
      ),
    );
  }

  static Map<String, int> _deliveredOf(Object? raw) {
    if (raw is! List) return const {};
    final delivered = <String, int>{};
    for (final line in raw) {
      if (line is! Map) continue;
      final id = line.text('id');
      final quantity = line.integer('deliveredQuantity');
      if (id != null && quantity != null) delivered[id] = quantity;
    }
    return delivered;
  }
}
