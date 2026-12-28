import 'package:school_app_flutter/features/documents/domain/signed_qr/signed_receipt_qr_source.dart';
import 'package:school_app_flutter/features/documents/domain/receipt_emission_day.dart';
import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/documents/data/local/provisional_ticket_dao.dart';
import 'package:school_app_flutter/features/documents/domain/repositories/provisional_ticket_repository.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_finance_entities.dart';

/// Assemble le ticket depuis les lignes locales.
///
/// Le **solde** n'est pas recalculé ici : il est demandé au domaine Facturation
/// (`getCharges`), seul détenteur de la sémantique money-grade du reste à payer
/// — lequel compose le miroir autoritaire et les encaissements pas encore
/// remontés. Répliquer ce SQL ici ferait diverger deux vérités sur l'argent.
class ProvisionalTicketRepositoryImpl implements ProvisionalTicketRepository {
  final ProvisionalTicketDao _dao;
  final FinanceOfflineRepository _finance;
  final PaymentReceiptResolver _receipts;

  /// Le QR signé d'un reçu de carnet (audit FAC-13) ; absent, le ticket sort
  /// sans lui.
  final SignedReceiptQrSource? _signedQr;

  // ⚠️ Plus de `DeviceIdentityService` ici. Il ne servait qu'à refuser le
  // rattrapage hors du poste d'encaissement ; la réimpression étant libre et la
  // pièce se composant entière depuis un versement descendu par pull, la
  // dépendance n'avait plus d'objet — la garder aurait laissé croire que
  // l'appareil décide encore de quelque chose.
  const ProvisionalTicketRepositoryImpl({
    required ProvisionalTicketDao dao,
    required FinanceOfflineRepository finance,
    required PaymentReceiptResolver receipts,
    SignedReceiptQrSource? signedQr,
  }) : _dao = dao,
       _finance = finance,
       _receipts = receipts,
       _signedQr = signedQr;

  @override
  Future<void> markTicketPrinted(String paymentId) async {
    try {
      await _dao.markTicketPrinted(paymentId, DateTime.now());
    } catch (_) {
      // Muet par contrat : le papier est déjà dans la main du parent quand
      // cette écriture a lieu. La faire échouer bruyamment ferait croire à une
      // impression ratée ; la perdre en silence fera au pire réapparaître le
      // rattrapage sur un versement déjà servi.
    }
  }

  @override
  Future<DateTime?> ticketPrintedAt(String paymentId) async {
    try {
      return await _dao.findTicketPrintedAt(paymentId);
    } catch (_) {
      // Lecture illisible : on répond « aucun papier connu ». Le bouton reste
      // offert de toute façon — seule la phrase qui l'accompagne s'appauvrit,
      // et une phrase muette vaut mieux qu'une date inventée.
      return null;
    }
  }

  @override
  Future<Either<Failure, TicketReceiptModel>> buildForPayment({
    required String paymentId,
    required TicketLabels labels,
  }) async {
    try {
      final payment = await _dao.findPayment(paymentId);
      if (payment == null) {
        return const Left(
          NotFoundFailure('Encaissement introuvable en local.'),
        );
      }

      final student = await _dao.findStudent(payment.studentId);
      final school = await _dao.findSchool();
      final classroomName = await _dao.findClassroomName(
        studentId: payment.studentId,
        academicYearId: payment.academicYearId,
      );
      // Le matricule de l'ANNÉE du versement : il vit sur l'inscription, pas
      // sur l'élève.
      final annualMatriculation = await _dao.findAnnualMatriculationNumber(
        studentId: payment.studentId,
        academicYearId: payment.academicYearId,
      );
      final allocations = await _dao.findAllocations(paymentId);
      final tenders = await _dao.findTenders(paymentId);
      // Le numéro du reçu, d'où qu'il vienne : ligne locale, ou cache des
      // pièces pour un versement encaissé sur une autre caisse.
      final receipt = await _receipts.resolve(paymentId);
      // Reçu retiré ou versement annulé : aucun papier ne doit plus attester
      // ce versement. La fiche masque déjà la ligne ; ceci ferme les autres
      // chemins d'impression.
      if (receipt.isCancelled || await _dao.hasLiveCorrection(paymentId)) {
        return const Left(
          ValidationFailure('Reçu ou versement annulé : pas de ticket.'),
        );
      }
      // Un ticket ne sort qu'avec le numéro DÉFINITIF de son reçu
      // (continuité des tickets RC, lot D) : un `PROV-…` imprimé laissait dans
      // la pile du promoteur un papier sans numéro de la série.
      // Le numéro du carnet (FAC-01) vaut numéro de la série : il est
      // réservé à cette tablette et ne resservira jamais.
      if (!receipt.isPrintable) {
        return const Left(ReceiptAwaitingNumberFailure());
      }
      // Ce que l'élève a déjà versé cette année, AVANT ce ticket. Le bloc se
      // lit sous le solde : ce que je viens de payer, ce qu'il me reste, ce que
      // j'avais déjà versé.
      //
      // Arrêté à CE versement (audit FAC-16) : un ticket réimprimé ne montre
      // ni les versements postérieurs, ni le solde qu'ils ont fait baisser.
      // L'ordre est celui de la caisse : l'instant du versement, puis l'id à
      // instant égal ; les versements annulés n'y sont pas.
      final cut = _CashOrderCut(paymentId, payment.paidAt);
      final history = [
        for (final row in await _dao.findPaymentHistory(
          studentId: payment.studentId,
          academicYearId: payment.academicYearId,
          excludePaymentId: paymentId,
        ))
          if (!cut.isLater(row.paymentId, row.paidAt)) row,
      ];
      final paidLater = <String, int>{};
      for (final row in await _dao.findOtherAllocations(
        studentId: payment.studentId,
        excludePaymentId: paymentId,
      )) {
        if (!cut.isLater(row.paymentId, row.paidAt)) continue;
        paidLater[row.chargeId] =
            (paidLater[row.chargeId] ?? 0) + row.amountInCents;
      }
      final yearCharges = await _yearCharges(
        studentId: payment.studentId,
        academicYearId: payment.academicYearId,
      );

      // Le solde des SEULS frais que ce versement a réglés, une ligne par
      // (frais, devise) — exactement les clés de la répartition juste
      // au-dessus. Un parent qui règle les frais divers vient chercher leur
      // solde : lui imprimer celui du minerval, c'est lui faire lire une dette
      // qu'il n'est pas venu payer, sur la pièce d'un versement qui ne la
      // touche pas.
      //
      // La devise est celle des CRÉANCES touchées, pas des billets posés : un
      // solde se dit dans la devise où la dette existe.
      final remaining = await _remainingByCharge(
        studentId: payment.studentId,
        charges: yearCharges,
        paidLater: paidLater,
        paidFees: {
          for (final allocation in allocations)
            _feeKey(
              allocation.feeItemId ?? allocation.feeCode,
              allocation.currency,
            ),
        },
      );

      return Right(
        TicketReceiptModel(
          // Une école inconnue n'empêche pas d'imprimer : le ticket vaut par son
          // montant et son caissier, pas par son en-tête. Chaque ligne absente
          // s'escamote d'elle-même, donc un référentiel non pullé produit un
          // en-tête COURT, jamais un en-tête troué.
          schoolName: school?.name ?? '',
          schoolLocality: school?.locality,
          schoolAddress: school?.address,
          schoolEmail: school?.email,
          schoolPhone: school?.phone,
          schoolTillPhone: school?.tillPhone,
          studentFullName: student?.fullName ?? '',
          matriculationNumber: student?.matriculationNumber,
          annualMatriculationNumber: annualMatriculation,
          classroomName: classroomName,
          reference: receipt.number!,
          // Toujours scellé : la garde au-dessus refuse un reçu provisoire.
          isProvisional: false,
          paidAt: _parsePaidAt(payment.paidAt),
          receiptIssuedOn: ReceiptEmissionDay.toDate(receipt.emittedOn),
          // Le QR du reçu scellé (`/d/`) dès qu'il existe ; avant, celui d'un
          // numéro de carnet, signé par la tablette (FAC-13).
          verificationUrl:
              receipt.verificationUrl ??
              (receipt.status == PaymentReceiptStatus.book
                  ? await _signedUrl(payment, receipt.number!, tenders)
                  : null),
          edition: receipt.edition,
          // Les `cashier_*` de ce poste, puis l'attribution serveur : le patch
          // de pull ne réécrit jamais les premiers, donc un versement encaissé
          // sur une AUTRE caisse n'a que la seconde. Sans ce repli, son ticket
          // sortirait sans personne à qui l'imputer (RG-012-11).
          cashierFullName: payment.cashierFullName,
          // `null`, jamais `''` — c'est ce que le gabarit lit pour escamoter le
          // bloc payeur entier plutôt que d'imprimer un cadre vide.
          payerFullName: payment.payerFullName,
          payerPhoneNumber: payment.payerPhoneNumber,
          // Guichet v2 : le lien du payeur (§2.3), le mobile money (§2.5) et
          // la monnaie rendue (§2.2 B), traduits par les libellés.
          payerRelationshipName:
              labels.payerRelationshipNames[payment.payerRelationship],
          mobileMoneyMethodName: payment.isMobileMoney
              ? labels.mobileMoneyMethodName
              : null,
          mobileMoneyOperatorName: payment.isMobileMoney
              ? labels.mobileMoneyOperatorNames[payment.mobileMoneyOperator]
              : null,
          externalReference: payment.isMobileMoney
              ? payment.externalReference
              : null,
          changeGiven: payment.changeGiven,
          // Ce que le TIROIR a vu, et non ce que les imputations totalisent :
          // c'est toute la correction de ce lot. Le montant reçu du ticket en
          // dérive (`TicketReceiptModel.amountReceived`), il n'est plus posable
          // à la main.
          tenders: [
            for (final tender in tenders)
              TicketTenderLine(
                amountInCents: tender.amountInCents,
                currency: tender.currency,
                rateMicros: tender.rateMicros,
                pivotCurrency: tender.pivotCurrency,
                rateText: tender.rateText,
                roundingInCents: tender.roundingInCents,
              ),
          ],
          allocations: allocations
              .map(
                (a) => TicketAllocationLine(
                  label: a.label,
                  amountInCents: a.amountInCents,
                  currency: a.currency,
                ),
              )
              .toList(growable: false),
          remainingByCharge: remaining,
          paymentHistory: _historyEntries(history),
          // Le premier papier de cette tablette, ou un nouveau tirage
          // (audit FAC-14).
          printMention: await _printMention(paymentId),
          // Ce qui reste exigible au jour du versement, juste après lui
          // (audit FAC-15). Rien d'imprimé quand la tablette ne sait pas le
          // calculer : créances illisibles ou absentes (les frais réglés n'y
          // sont pas — « Échéances à jour » serait une affirmation gratuite),
          // ou jour du versement illisible (l'horloge du poste n'est pas
          // celle du versement).
          exigibleAfter:
              yearCharges == null || remaining.isEmpty || cut.instant == null
              ? null
              : _exigibleAfter(
                  yearCharges,
                  paidLater,
                  SchoolTime.today(cut.instant!),
                ),
          // ⚠️ Le total **dérive des lignes imprimées**, il n'est pas recalculé
          // à côté. Un parent additionne ce qu'il lit : deux chemins de calcul
          // finiraient par diverger, et l'écart apparaîtrait sur le papier —
          // exactement ce que la ligne d'avance ferme déjà dans la ventilation.
          remainingBalance: remaining.isEmpty
              ? null
              : MoneyBag.sumBy(
                  remaining,
                  (l) => Money.parse(l.amountInCents, l.currency),
                ),
          labels: labels,
        ),
      );
    } catch (e) {
      return Left(StorageFailure('Ticket illisible en local : $e'));
    }
  }

  /// Le QR signé d'un versement de ce carnet, `null` si la tablette ne peut
  /// pas le signer (voir [SignedReceiptQrSource]).
  Future<String?> _signedUrl(
    TicketPaymentRow payment,
    String receiptNumber,
    List<TicketTenderRow> tenders,
  ) async {
    final source = _signedQr;
    final deviceId = payment.deviceId;
    final paidAt = DateTime.tryParse(payment.paidAt);
    if (source == null || deviceId == null || paidAt == null) return null;
    return source.urlFor(
      deviceId: deviceId,
      receiptNumber: receiptNumber,
      paymentId: payment.id,
      paidAt: paidAt,
      tendered: [
        for (final t in tenders)
          if (t.amountInCents > 0) Money(t.amountInCents, t.currency),
      ],
      studentId: payment.studentId,
    );
  }

  /// ORIGINAL au premier papier de cette tablette, DUPLICATA ensuite (audit
  /// FAC-14). Trace illisible : aucune mention — dans le doute, ne jamais
  /// imprimer un second « original ».
  Future<TicketPrintMention?> _printMention(String paymentId) async {
    try {
      return await _dao.findTicketPrintedAt(paymentId) == null
          ? TicketPrintMention.original
          : TicketPrintMention.duplicate;
    } catch (_) {
      return null;
    }
  }

  /// Replie les lignes plates du DAO en **un sac de monnaie par versement**.
  ///
  /// L'ordre de la requête est conservé — le plus récent d'abord — parce qu'une
  /// `Map` Dart itère dans l'ordre d'insertion. C'est ce qui fait que deux
  /// tirages du même ticket sortent identiques, là où un regroupement par clé
  /// triée les rendrait dépendants de l'alphabet des uuid.
  ///
  /// Les dates passent par `toLocal()` comme celle du versement courant : sans
  /// elle, un versement pris à 00 h 30 à Kinshasa s'imprimerait daté de la
  /// veille, et l'historique contredirait la ligne « Date : » d'un ticket tiré
  /// ce jour-là.
  ///
  /// ⚠️ **Mais PAS par [_parsePaidAt], et c'est la seule divergence.** Celui-ci
  /// retombe sur l'instant courant quand la chaîne est illisible — juste pour
  /// le versement en cours, dont le geste de caisse a bien lieu maintenant.
  /// Appliqué à un versement ANCIEN, ce repli le daterait d'aujourd'hui : une
  /// date fausse sur un papier remis à un parent, là où l'omission de la ligne
  /// ne coûte qu'un versement de moins sous un total qui reste, lui, la somme
  /// exacte de ce qui est imprimé.
  static List<TicketHistoryEntry> _historyEntries(List<TicketHistoryRow> rows) {
    final byPayment = <String, List<Money>>{};
    final paidAt = <String, DateTime>{};
    for (final row in rows) {
      final at =
          paidAt[row.paymentId] ?? DateTime.tryParse(row.paidAt)?.toLocal();
      if (at == null) continue;
      paidAt[row.paymentId] = at;
      (byPayment[row.paymentId] ??= <Money>[]).add(
        Money.parse(row.amountInCents, row.currency),
      );
    }
    return [
      for (final entry in byPayment.entries)
        TicketHistoryEntry(
          paidAt: paidAt[entry.key]!,
          received: MoneyBag.of(entry.value),
        ),
    ];
  }

  /// Reste à payer des **frais que ce versement a réglés**, dans l'année du
  /// versement.
  ///
  /// Les deux filtres sont indispensables, pour deux raisons distinctes :
  ///
  /// - **l'année** : `getCharges` ne filtre que sur l'élève, alors que toute
  ///   l'UI Facturation lit les créances scopées à l'année. Sans ce filtre, un
  ///   élève réinscrit verrait son arriéré N-1 additionné au reste dû N, et le
  ///   ticket imprimerait un solde différent de celui affiché à l'écran au même
  ///   instant — sur un papier remis à un parent ;
  /// - **les frais réglés** ([paidFees], clés `FRAIS|DEVISE` de la
  ///   répartition) : le ticket est la pièce de CE versement. Le filtre sur la
  ///   seule devise qui vivait ici imprimait le minerval sous un versement de
  ///   frais divers dès que les deux étaient en francs. La devise reste dans la
  ///   clé : additionner deux unités produirait un chiffre faux.
  ///
  /// Le reste dû, **une ligne par (frais, devise)**, dans l'ordre où les
  /// créances remontent. Le frais regroupe les tranches : c'est « le solde de la
  /// scolarité » qui s'imprime, pas celui de sa deuxième tranche. Sans frais
  /// connu, la nature en tient lieu.
  ///
  /// Le nom est celui que l'école a donné au frais, sinon le titre de sa nature,
  /// sinon le libellé de la créance — **la même règle que la ventilation juste au-dessus**, et
  /// c'est ce qui compte : deux noms pour un même frais sur le même papier
  /// feraient chercher au parent la différence entre eux.
  ///
  /// ⚠️ **Un frais soldé s'imprime À ZÉRO**, il n'est plus escamoté.
  /// L'omission valait tant que le bloc listait tous les frais de l'élève ; il
  /// ne porte plus que ceux que le parent vient de régler, et « 0 » est
  /// précisément ce qu'il vient lire. Omis, le frais emporterait le bloc
  /// entier au versement qui le solde — et un ticket sans solde se lit comme un
  /// solde inconnu.
  ///
  /// Liste vide dès que la lecture échoue, que l'année est inconnue, ou
  /// qu'aucune créance ne correspond : le ticket omet alors le bloc, ce qu'il
  /// sait faire.
  Future<List<TicketAllocationLine>> _remainingByCharge({
    required String studentId,
    required List<LocalStudentCharge>? charges,
    required Map<String, int> paidLater,
    required Set<String> paidFees,
  }) async {
    const empty = <TicketAllocationLine>[];
    if (charges == null || paidFees.isEmpty) return empty;

    final fees = await _dao.feeItemsByCharge(studentId);
    final titles = await _dao.feeSectionTitles();
    {
      final list = charges;
      final grouped = <String, TicketAllocationLine>{};
      for (final c in list) {
        final fee = fees[c.id];
        final natureKey = _feeKey(c.feeCode, c.currency);
        final key = fee == null ? natureKey : _feeKey(fee.id, c.currency);
        // Une imputation dont le frais n'a pas été retrouvé n'a que sa nature :
        // son solde s'imprime quand même.
        if (!paidFees.contains(key) && !paidFees.contains(natureKey)) continue;
        final existing = grouped[key];
        grouped[key] = TicketAllocationLine(
          // Premier nom du groupe, comme la ventilation : nom du frais, titre
          // de section, puis libellé de la créance.
          label:
              existing?.label ??
              fee?.name ??
              (titles[c.feeCode.trim().toUpperCase()] ?? c.label),
          amountInCents:
              (existing?.amountInCents ?? 0) + _remainingAfter(c, paidLater),
          currency: c.currency,
        );
      }
      return grouped.values.toList(growable: false);
    }
  }

  /// Les créances de l'année du versement, ou `null` quand elles sont
  /// illisibles ou l'année inconnue — le ticket omet alors ses blocs.
  ///
  /// `belongsToYear` et pas une égalité stricte : une créance sans année
  /// compte dans TOUTES les années (cf. sa note).
  Future<List<LocalStudentCharge>?> _yearCharges({
    required String studentId,
    required String? academicYearId,
  }) async {
    if (academicYearId == null || academicYearId.isEmpty) return null;
    final charges = await _finance.getCharges(studentId);
    return charges.fold(
      (_) => null,
      (list) => [
        for (final c in list)
          if (c.belongsToYear(academicYearId)) c,
      ],
    );
  }

  /// Le reste d'une créance **juste après** ce versement : le payé d'aujourd'hui,
  /// moins ce qui a été payé dessus plus tard.
  static int _remainingAfter(LocalStudentCharge c, Map<String, int> paidLater) {
    final paid = c.optimisticPaidInCents - (paidLater[c.id] ?? 0);
    final remaining = c.expectedAmountInCents - paid;
    return remaining < 0 ? 0 : remaining;
  }

  /// L'exigible juste après ce versement, au jour du versement : le reste des
  /// créances dont l'échéance est passée ou tombe ce jour-là, par devise —
  /// la règle d'exigible convenue avec le serveur.
  static MoneyBag _exigibleAfter(
    List<LocalStudentCharge> charges,
    Map<String, int> paidLater,
    DateTime day,
  ) {
    final due = <Money>[];
    for (final c in charges) {
      final dueDay = SchoolTime.dueDay(c.dueAt);
      if (dueDay == null || dueDay.isAfter(day)) continue;
      final remaining = _remainingAfter(c, paidLater);
      if (remaining > 0) due.add(Money.parse(remaining, c.currency));
    }
    return MoneyBag.of(due);
  }

  /// La clé d'un frais sur le ticket : le frais (sinon sa nature) et sa devise,
  /// normalisés.
  ///
  /// Partagée par la répartition (ce que le versement a réglé) et les créances
  /// (ce qu'il en reste) : une casse ou une espace de trop d'un seul côté
  /// ferait sortir du solde le frais même qui vient d'être payé.
  static String _feeKey(String fee, String currency) =>
      '${fee.trim().toUpperCase()}|${CurrencyCode.normalize(currency)}';

  /// `paid_at` est une date terrain ISO-8601, écrite en **UTC** à
  /// l'encaissement. Le ticket doit porter l'heure du GUICHET : sans
  /// `toLocal()`, un versement pris à 00 h 30 à Kinshasa (UTC+1) s'imprimerait
  /// daté de la veille, irrapprochable de la caisse du jour.
  ///
  /// Une valeur illisible ne doit pas empêcher l'impression : on retombe sur
  /// l'instant courant, seconde meilleure approximation du geste de caisse.
  static DateTime _parsePaidAt(String raw) =>
      (DateTime.tryParse(raw) ?? DateTime.now()).toLocal();
}

/// L'ordre de la caisse autour d'un versement : un autre versement est
/// « postérieur » s'il a été pris plus tard, ou au même instant avec un id
/// plus grand. Un instant illisible ne coupe rien.
class _CashOrderCut {
  final String paymentId;
  final DateTime? instant;

  _CashOrderCut(this.paymentId, String paidAt)
    : instant = DateTime.tryParse(paidAt);

  bool isLater(String otherId, String otherPaidAt) {
    final mine = instant;
    final theirs = DateTime.tryParse(otherPaidAt);
    if (mine == null || theirs == null) return false;
    if (theirs.isAfter(mine)) return true;
    return theirs.isAtSameMomentAs(mine) && otherId.compareTo(paymentId) > 0;
  }
}
