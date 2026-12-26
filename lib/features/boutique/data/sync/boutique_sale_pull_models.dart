import 'package:school_app_flutter/features/boutique/data/sync/shop_change_given.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/documents/domain/receipt_emission_day.dart';
import 'package:school_app_flutter/features/documents/domain/receipt_verification_url.dart';

/// Une vente telle qu'un delta de synchronisation la décrit.
///
/// **Ce que ce flux apporte et qu'aucun autre ne donne** : une caisse apprend
/// les ventes faites *ailleurs* — à l'autre guichet, ou par elle-même avant une
/// réinstallation. Sans lui, le total de caisse affiché sur un poste ne
/// compterait que ce que ce poste a lui-même vendu, et deux caissiers verraient
/// deux caisses différentes le même jour.
///
/// Les lignes descendent **avec** la vente, contrairement au delta des pièces
/// éditiques qui ne porte que des métadonnées : un panier pèse quelques
/// centaines d'octets, et rouvrir un ticket exige son détail.
class BoutiqueSaleDeltaDto {
  final String id;
  final String academicYearId;

  /// Nom composé, dérivé serveur.
  final String? payerName;

  /// Identité découpée — descendue depuis l'alignement du contrat. Absente sur
  /// une vente d'avant, où seul [payerName] existe.
  final String? payerFirstName;
  final String? payerLastName;
  final String? payerMiddleName;

  final String? payerPhoneNumber;

  /// L'agent qui a encaissé, résolu à l'envoi — jamais l'adresse e-mail de
  /// connexion, qui n'a rien à faire sur un ticket.
  final String? collectedById;
  final String? collectedByName;

  /// Ce qui a été encaissé, **une entrée par devise**, dérivé des lignes.
  final MoneyBag amounts;
  final String soldAt;

  /// `null` **tant que le reçu n'est pas scellé** : le poste sait alors qu'il
  /// garde son ticket provisoire. C'est la seule voie différée par laquelle un
  /// scellement tardif redescend.
  final String? receiptDocumentId;

  /// Le **numéro** de ce reçu, celui qu'on lit et qu'on imprime. Le serveur le
  /// résout depuis son annuaire des pièces : `null` quand
  /// [receiptDocumentId] l'est, et aussi quand l'annuaire ne le résout plus.
  final String? receiptNumber;

  /// Jour d'émission du reçu (`receiptEmittedAt`, demande D3 au back) : `null`
  /// tant que le serveur ne l'envoie pas.
  final String? receiptEmittedOn;

  /// URL du QR du reçu (`receiptVerificationUrl`, demande D3 au back).
  final String? receiptVerificationUrl;

  final List<BoutiqueSaleLineDeltaDto> lines;

  /// Ce qui est réellement **entré dans le tiroir**, une entrée par devise
  /// reçue.
  ///
  /// `amounts` dit ce que la vente a **soldé**, en devise de catalogue ; ceci
  /// dit ce qui a été **perçu**. Les deux ne s'additionnent pas et ne se
  /// convertissent pas l'un dans l'autre.
  ///
  /// Vide sur une vente d'avant l'alignement du contrat : le poste retombe
  /// alors sur l'identité écrite par le backfill de la v42 — jamais sur une
  /// lecture des lignes, qui ferait deux voies de lecture.
  final List<BoutiqueSaleTenderDeltaDto> tenders;

  /// La monnaie rendue en francs, en centimes ; `null` : aucune.
  final int? changeGivenInCents;

  final String serverUpdatedAt;

  final String? cancelledAt;
  final String? cancelledByName;
  final String? cancellationReasonCode;
  final String? cancellationNote;

  const BoutiqueSaleDeltaDto({
    required this.id,
    required this.academicYearId,
    this.payerName,
    this.payerFirstName,
    this.payerLastName,
    this.payerMiddleName,
    this.payerPhoneNumber,
    this.collectedById,
    this.collectedByName,
    required this.amounts,
    required this.soldAt,
    this.receiptDocumentId,
    this.receiptNumber,
    this.receiptEmittedOn,
    this.receiptVerificationUrl,
    this.lines = const [],
    this.tenders = const [],
    this.changeGivenInCents,
    required this.serverUpdatedAt,
    this.cancelledAt,
    this.cancelledByName,
    this.cancellationReasonCode,
    this.cancellationNote,
  });

  factory BoutiqueSaleDeltaDto.fromJson(Map<String, dynamic> j) =>
      BoutiqueSaleDeltaDto(
        id: j['id'] as String,
        academicYearId: j['academicYearId'] as String,
        payerName: j['payerName'] as String?,
        payerFirstName: j['payerFirstName'] as String?,
        payerLastName: j['payerLastName'] as String?,
        payerMiddleName: j['payerMiddleName'] as String?,
        payerPhoneNumber: j['payerPhoneNumber'] as String?,
        collectedById: j['collectedById'] as String?,
        collectedByName: j['collectedByName'] as String?,
        amounts: MoneyBag.of([
          for (final raw in (j['amounts'] as List<dynamic>? ?? const []))
            if (raw is Map<String, dynamic>)
              Money.parse(
                (raw['amountInCents'] as num?)?.toInt() ?? 0,
                (raw['currency'] as String?) ?? '',
              ),
        ]),
        soldAt: j['soldAt'] as String,
        receiptDocumentId: j['receiptDocumentId'] as String?,
        receiptNumber: j['receiptNumber'] as String?,
        receiptEmittedOn: ReceiptEmissionDay.fromIso(j['receiptEmittedAt']),
        receiptVerificationUrl: ReceiptVerificationUrl.normalize(
          j['receiptVerificationUrl'],
        ),
        lines: [
          for (final line in (j['lines'] as List<dynamic>? ?? const []))
            if (line is Map<String, dynamic>)
              BoutiqueSaleLineDeltaDto.fromJson(line),
        ],
        tenders: [
          for (final tender in (j['tenders'] as List<dynamic>? ?? const []))
            if (tender is Map<String, dynamic>)
              BoutiqueSaleTenderDeltaDto.fromJson(tender),
        ],
        changeGivenInCents: ShopChangeGiven.fromWire(j['changeGiven']),
        serverUpdatedAt: j['serverUpdatedAt'] as String,
        cancelledAt: j['cancelledAt'] as String?,
        cancelledByName: j['cancelledByName'] as String?,
        cancellationReasonCode: j['cancellationReasonCode'] as String?,
        cancellationNote: j['cancellationNote'] as String?,
      );
}

/// Une ligne d'encaissement, telle qu'elle redescend.
///
/// **Aucun lien vers une ligne du panier**, comme en base : le client a posé une
/// somme, pas un billet par article. La part de chaque ligne se dérive du taux,
/// elle ne se transporte pas.
class BoutiqueSaleTenderDeltaDto {
  final String id;

  /// Le **net conservé**, jamais le montant présenté.
  final int amountInCents;

  /// La devise réellement tendue.
  final String currency;

  /// Le taux appliqué, en **décimal** sur le fil — les micro-unités sont une
  /// convention locale. `null` vaut 1, licite quand les deux devises sont la
  /// même.
  final double? rate;

  /// Le taux exact, quand six décimales ne le tiennent pas.
  final String? rateText;

  /// La devise du **catalogue** que cette entrée règle. `null` vaut [currency].
  final String? pivotCurrency;

  final int roundingInCents;

  const BoutiqueSaleTenderDeltaDto({
    required this.id,
    required this.amountInCents,
    required this.currency,
    this.rate,
    this.rateText,
    this.pivotCurrency,
    this.roundingInCents = 0,
  });

  /// Lecture **tolérante** : un poste qui refuserait une ligne d'encaissement
  /// mal formée perdrait la vente entière au pull, alors qu'elle est déjà
  /// encaissée et déjà remise.
  factory BoutiqueSaleTenderDeltaDto.fromJson(Map<String, dynamic> j) =>
      BoutiqueSaleTenderDeltaDto(
        id: (j['id'] as String?) ?? '',
        amountInCents: (j['amountInCents'] as num?)?.toInt() ?? 0,
        currency: (j['currency'] as String?) ?? '',
        rate: double.tryParse('${j['rate']}'),
        rateText: ShopChangeGiven.exactRate(j['rate']),
        pivotCurrency: j['pivotCurrency'] as String?,
        roundingInCents: (j['roundingInCents'] as num?)?.toInt() ?? 0,
      );

  /// Le taux en micro-unités, tel que la base le porte. Un taux absent, nul ou
  /// négatif vaut l'identité : il diviserait ou inverserait de l'argent.
  int get rateMicros {
    final value = rate;
    if (value == null || value <= 0) return ExchangeRate.scale;
    return (value * ExchangeRate.scale).round();
  }
}

/// Une ligne du panier, telle qu'elle redescend.
class BoutiqueSaleLineDeltaDto {
  final String id;
  final String articleId;
  final String? articleLabel;
  final String? beneficiaryStudentId;
  final String? schoolLevelId;
  final String? size;
  final int quantity;
  final int unitPriceInCents;
  final int lineTotalInCents;

  /// La devise de CETTE ligne, telle que la caisse l'a encaissée.
  final String currency;

  /// `null` : serveur d'avant la v2, la ligne est réputée remise.
  final int? deliveredQuantity;

  const BoutiqueSaleLineDeltaDto({
    required this.id,
    required this.articleId,
    this.articleLabel,
    this.beneficiaryStudentId,
    this.schoolLevelId,
    this.size,
    required this.quantity,
    required this.unitPriceInCents,
    required this.lineTotalInCents,
    required this.currency,
    this.deliveredQuantity,
  });

  factory BoutiqueSaleLineDeltaDto.fromJson(Map<String, dynamic> j) =>
      BoutiqueSaleLineDeltaDto(
        id: j['id'] as String,
        articleId: j['articleId'] as String,
        articleLabel: j['articleLabel'] as String?,
        beneficiaryStudentId: j['beneficiaryStudentId'] as String?,
        schoolLevelId: j['schoolLevelId'] as String?,
        size: j['size'] as String?,
        quantity: (j['quantity'] as num).toInt(),
        unitPriceInCents: (j['unitPriceInCents'] as num).toInt(),
        lineTotalInCents: (j['lineTotalInCents'] as num).toInt(),
        currency: (j['currency'] as String?) ?? '',
        deliveredQuantity: (j['deliveredQuantity'] as num?)?.toInt(),
      );
}

/// Page keyset de ventes.
class BoutiqueSalePageDto implements KeysetPageDto<BoutiqueSaleDeltaDto> {
  @override
  final List<BoutiqueSaleDeltaDto> items;

  @override
  final KeysetPageEnvelope page;

  const BoutiqueSalePageDto({required this.items, required this.page});

  factory BoutiqueSalePageDto.fromJson(Map<String, dynamic> j) =>
      BoutiqueSalePageDto(
        items: [
          for (final item in (j['items'] as List<dynamic>? ?? const []))
            if (item is Map<String, dynamic>)
              BoutiqueSaleDeltaDto.fromJson(item),
        ],
        page: KeysetPageEnvelope.fromJson(j),
      );
}
