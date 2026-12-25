import 'package:school_app_flutter/core/formatters/text_capitalization_formatters.dart';
import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate_reader.dart';
import 'package:school_app_flutter/core/money/tender_composition.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_local_models.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_write_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_stock_dao.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_sale_sync_models.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/recorded_sale.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_sale_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_checkout.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_delivery.dart';

/// Encaissement local-first : la vente est écrite, l'outbox la portera.
///
/// **Rien ici n'attend le réseau.** Le guichet rend la monnaie et l'article
/// avant que le serveur ne sache quoi que ce soit — c'est le cas d'usage normal
/// d'une caisse, pas une dégradation.
class BoutiqueSaleRepositoryImpl implements BoutiqueSaleRepository {
  final BoutiqueSaleWriteDao _dao;
  final CurrentUserContext _currentUser;
  final IdGenerator _ids;
  final DeviceIdentityService _device;
  final Clock _now;

  /// L'horloge murale, d'où naît l'heure **métier** de la vente.
  ///
  /// Distincte de [_now] (horodatage technique de l'outbox, en millisecondes) :
  /// les tests figent l'un sans dater leurs ventes de 1970.
  final DateTime Function() _wallClock;

  /// La série de taux, relue **ici** et non reçue de l'écran : l'UI ne peut pas
  /// fabriquer un couple perçu/vendu que la base ne justifierait pas.
  final ExchangeRateReader? _rates;

  /// Le stock relu au moment d'écrire : c'est lui qui dit ce qui part avec le
  /// client et ce qui sera remis plus tard.
  final BoutiqueStockDao? _stock;

  /// Pousse l'outbox sans l'attendre, juste après l'écriture : le ticket ne
  /// sort qu'avec le numéro définitif, que seul l'ACK apporte. Même geste que
  /// l'encaissement d'un versement.
  final Future<void> Function()? _flush;

  const BoutiqueSaleRepositoryImpl({
    required BoutiqueSaleWriteDao dao,
    required CurrentUserContext currentUser,
    required IdGenerator ids,
    required DeviceIdentityService device,
    Clock now = systemClock,
    DateTime Function() wallClock = DateTime.now,
    ExchangeRateReader? rates,
    BoutiqueStockDao? stock,
    Future<void> Function()? flush,
  }) : _dao = dao,
       _currentUser = currentUser,
       _ids = ids,
       _device = device,
       _now = now,
       _wallClock = wallClock,
       _rates = rates,
       _stock = stock,
       _flush = flush;

  @override
  Future<Either<Failure, RecordedSale>> recordSale({
    required BoutiqueCart cart,
    required String academicYearId,
    required MoneyBag expectedDue,
    int expectedFrancChangeCents = 0,
    String? cashierName,
  }) async {
    final collectedAt = _wallClock();
    final checkout = CartCheckout.of(
      cart,
      usdToCdf: CartCheckout.rateAt(
        await _rates?.forCurrentSchool() ?? const <ExchangeRate>[],
        collectedAt,
      ),
    );
    // Un refus serveur arriverait sur une vente déjà encaissée : on refuse ici.
    final settlement = checkout.settlement;
    if (!checkout.canCollect || settlement == null) {
      return const Left(
        ValidationFailure('Le panier n\'est pas prêt à être encaissé.'),
      );
    }
    if (checkout.due != expectedDue ||
        checkout.francChangeCents != expectedFrancChangeCents) {
      return const Left(SaleAmountChangedFailure());
    }
    final schoolId = _currentUser.schoolId;
    if (schoolId == null || schoolId.isEmpty) {
      // Sans école, l'entrée d'outbox serait inéligible au flush scopé — elle
      // dormirait indéfiniment sans que rien ne le signale.
      return const Left(
        ValidationFailure('Aucune école courante : vente non enregistrée.'),
      );
    }
    final authorId = _currentUser.uid;
    if (authorId == null || authorId.isEmpty) {
      // `authorId` est vérifié par le serveur (403 si ce n'est pas le pousseur).
      // Pousser sans lui produirait un refus terminal sur de l'argent reçu.
      return const Left(
        ValidationFailure('Aucun utilisateur courant : vente non enregistrée.'),
      );
    }

    try {
      final nowMs = _now();
      final soldAt = collectedAt.toUtc().toIso8601String();
      final delivery = CartDelivery.of(
        cart,
        BoutiqueStock(await _stock?.levels(schoolId) ?? const {}),
      );
      final saleId = _ids.newId();
      final payer = cart.payer;
      // La vente porte ses montants PAR DEVISE, et chaque ligne la sienne : un
      // panier qui règle 450,00 $ d'uniformes et 90 000 FC de manuels est un
      // acte de caisse — une vente, un reçu, pas deux.
      //
      // Une devise dont les lignes totalisent zéro — un article offert — n'a
      // pas à figurer dans `amounts` : `withoutZeros` s'en charge.
      final amounts = cart.totals.withoutZeros;
      final deviceId = await _resolveDeviceId();

      final lines = <BoutiqueSaleLineLocalModel>[];
      final wireLines = <BoutiqueSaleLineInput>[];
      for (var index = 0; index < cart.lines.length; index++) {
        final line = cart.lines[index];
        // `canCollect` l'a déjà garanti ; on ne déréférence pas un prix nul sur
        // la foi d'un contrôle fait ailleurs.
        final unitPrice = line.unitPriceInCents;
        final lineTotal = line.lineTotalInCents;
        if (unitPrice == null || lineTotal == null) {
          return const Left(
            ValidationFailure('Une ligne du panier n\'a pas de prix résolu.'),
          );
        }

        // La clé du panier devient l'identifiant vendu : un panier revenu
        // après une coupure se reconnaît comme déjà encaissé.
        final lineId = line.key;
        lines.add(
          BoutiqueSaleLineLocalModel(
            id: lineId,
            saleId: saleId,
            articleId: line.article.id,
            // Libellé et code RECOPIÉS : le catalogue est remplacé en bloc à
            // chaque bundle, et cette vente doit rester lisible après le
            // retrait de son article.
            articleLabel: line.article.label,
            articleCode: line.article.code,
            beneficiaryStudentId: line.beneficiary?.studentId,
            beneficiaryName: line.beneficiary?.fullName,
            schoolLevelId: line.effectiveLevelId,
            size: line.size,
            quantity: line.quantity,
            deliveredQuantity: delivery.deliveredOf(line.key),
            unitPriceInCents: unitPrice,
            lineTotalInCents: lineTotal,
            // Celle de l'ARTICLE tel qu'il a été vendu : c'est ce que le tiroir
            // a reçu, et aucun rafraîchissement du catalogue ne le changera.
            currency: line.article.currency,
            position: index,
          ),
        );
        wireLines.add(
          BoutiqueSaleLineInput(
            id: lineId,
            deliveredQuantity: delivery.deliveredOf(line.key),
            articleId: line.article.id,
            beneficiaryStudentId: line.beneficiary?.studentId,
            schoolLevelId: line.effectiveLevelId,
            size: line.size,
            quantity: line.quantity,
            unitPriceInCents: unitPrice,
            lineTotalInCents: lineTotal,
            currency: line.article.currency,
          ),
        );
      }

      final phone = payer.phoneNumber.trim().isEmpty
          ? null
          : PhoneNumberFormat.canonicalE164(payer.phoneNumber);

      final sale = BoutiqueSaleLocalModel(
        id: saleId,
        schoolId: schoolId,
        academicYearId: academicYearId,
        // Noms de personne enregistrés en majuscules.
        payerLastName: toPersonNameCase(_orNull(payer.lastName)),
        payerMiddleName: toPersonNameCase(_orNull(payer.middleName)),
        payerFirstName: toPersonNameCase(_orNull(payer.firstName)),
        payerPhoneNumber: phone,
        // Composé ICI dans l'ordre du serveur — nom, post-nom, prénom, tous en
        // capitales comme les champs enregistrés. Le serveur le dérivera de
        // son côté ; le recopier permet au ticket imprimé au guichet de dire
        // la même chose que le reçu scellé, sans attendre la synchro.
        payerName: _composePayerName(
          payer.lastName,
          payer.middleName,
          payer.firstName,
        ),
        collectedById: authorId,
        collectedByName: cashierName,
        soldAt: soldAt,
        deviceId: deviceId,
        updatedAt: nowMs,
        changeGivenInCents: settlement.changeCdfCents > 0
            ? settlement.changeCdfCents
            : null,
      );

      final tenders = settlement.tenders;
      // Le couple perçu/vendu se vérifie hors arrondi : celui-ci est déclaré à
      // part, et dépasserait la tolérance de conversion. Un prix en francs
      // payé en dollars n'y passe pas : son rendu se rapproche par construction
      // (`CounterConversion`, vecteurs partagés avec le serveur).
      bool inDollars(String pivot, String currency) =>
          pivot == CurrencyCode.cdf && currency == CurrencyCode.usd;
      final violation = TenderComposition.check(
        allocations: amounts.entries.where(
          (m) => !tenders.any(
            (t) =>
                t.pivotCurrency == m.currency &&
                inDollars(t.pivotCurrency, t.currency),
          ),
        ),
        tenders: [
          for (final tender in tenders)
            if (!inDollars(tender.pivotCurrency, tender.currency))
              TenderDraft(
                amountInCents: tender.amountInCents - tender.roundingInCents,
                currency: tender.currency,
                rateMicros: tender.rateMicros,
                pivotCurrency: tender.pivotCurrency,
              ),
        ],
      );
      if (violation != null) {
        return Left(ValidationFailure(violation.message));
      }

      final request = BoutiqueSaleRequest(
        sale: BoutiqueSaleInput(
          id: saleId,
          academicYearId: academicYearId,
          payerLastName: sale.payerLastName,
          payerFirstName: sale.payerFirstName,
          payerMiddleName: sale.payerMiddleName,
          payerPhoneNumber: phone,
          amounts: amounts,
          tenders: tenders,
          changeGivenInCents: sale.changeGivenInCents,
          soldAt: soldAt,
          saleContract: BoutiqueSaleInput.contractV2,
        ),
        lines: wireLines,
        authorId: authorId,
      );

      await _dao.recordSale(
        sale: sale,
        lines: lines,
        request: request,
        outboxEntryId: _ids.newId(),
        schoolId: schoolId,
        nowMs: nowMs,
        tenders: [
          for (final tender in tenders)
            BoutiqueSaleTenderLocalModel(
              id: _ids.newId(),
              saleId: saleId,
              amountInCents: tender.amountInCents,
              currency: tender.currency,
              rateMicros: tender.rateMicros,
              rateText: tender.rateText,
              pivotCurrency: tender.pivotCurrency,
              roundingInCents: tender.roundingInCents,
            ),
        ],
      );

      _flushQuietly();
      return Right(RecordedSale(sale: sale, lines: lines));
    } catch (e) {
      // L'écriture est atomique : si elle échoue, RIEN n'a été posé, et le
      // guichet peut réessayer sans risque de double vente.
      return Left(StorageFailure('Vente non enregistrée : $e'));
    }
  }

  /// Le flush part sans être attendu, et ne peut rien faire échouer : la vente
  /// est écrite, une synchro qui lève ne la reprend pas.
  void _flushQuietly() {
    final flush = _flush;
    if (flush == null) return;
    unawaited(flush().catchError((Object _) {}));
  }

  /// `NOM Post-nom Prénom`, nom en capitales — l'ordre RDC, et celui que le
  /// serveur applique.
  /// `null` quand le triplet entier est vide — **jamais `''`**.
  ///
  /// C'est ce que le ticket lit pour escamoter son bloc payeur, et c'est la
  /// règle que le serveur s'est donnée en V114 : « pas de payeur » est un fait,
  /// pas un nom de longueur zéro. Une chaîne vide ferait imprimer un cadre
  /// creux, qui sur une pièce se lit comme une mention effacée.
  static String? _composePayerName(
    String lastName,
    String middleName,
    String firstName,
  ) => _orNull(
    [
      lastName.trim().toUpperCase(),
      middleName.trim().toUpperCase(),
      firstName.trim().toUpperCase(),
    ].where((part) => part.isNotEmpty).join(' '),
  );

  static String? _orNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Best-effort : un identifiant d'appareil indisponible laisse la colonne
  /// vide, jamais un encaissement en échec.
  Future<String?> _resolveDeviceId() async {
    try {
      return await _device.getOrCreateDeviceId();
    } catch (_) {
      return null;
    }
  }
}
