import 'package:school_app_flutter/core/database/projections/enrollment_suspension_sql.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/models/payment_local_model.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/finance_offline_enums.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_sections.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_status.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/payment_in_force_sql.dart';

/// Ce qu'il faut lire, et seulement ça, pour imprimer un reçu provisoire.
///
/// DAO **dédié** plutôt que trois lectures empruntées à Inscription, Classe et
/// Facturation : le ticket a ses propres besoins (identité d'école, matricule,
/// nom de classe, caissier stampé sur le paiement), et les disperser rendrait
/// impossible de vérifier d'un coup d'œil que le gabarit n'invente rien.
///
/// Toutes les lectures rendent `null` plutôt que de lever : un référentiel non
/// encore pullé est un cas NORMAL hors ligne, et le gabarit sait taire ce qu'il
/// ne connaît pas.
class ProvisionalTicketDao {
  final DatabaseExecutor _db;

  const ProvisionalTicketDao(this._db);

  /// Ce qui est **entré dans le tiroir** pour ce versement, ligne par ligne.
  ///
  /// Lu depuis `payment_tenders`, jamais dérivé des imputations : le champ
  /// « montant reçu » du ticket portait de l'imputé, et le jour où un franc
  /// règle un dollar il annoncerait des dollars à un parent qui a posé des
  /// francs. Le backfill de la v41 garantit qu'aucun versement n'est sans
  /// ligne — il n'y a donc **pas** de repli sur les allocations, qui ferait la
  /// seconde voie de lecture qu'on s'interdit.
  ///
  /// Regroupé par (devise reçue, pivot, taux) : deux lignes d'une même pile de
  /// billets s'impriment comme une seule, ce qu'elles étaient sur le comptoir.
  ///
  /// Le taux exact (`rate_text`, v208) suit le taux en micro-unités : un frais
  /// en francs réglé en dollars porte le taux inverse, que six décimales
  /// arrondissent (`1 / 2 850` → `0.000351`). L'arrondi déclaré du guichet v2
  /// (`rounding_in_cents`, en centimes de francs) s'additionne avec le perçu.
  Future<List<TicketTenderRow>> findTenders(String paymentId) async {
    final rows = await _db.rawQuery(
      'SELECT currency, pivot_currency, rate_micros, rate_text, '
      'SUM(amount_in_cents) AS total, '
      'SUM(COALESCE(rounding_in_cents, 0)) AS rounding '
      'FROM payment_tenders WHERE payment_id = ? '
      'GROUP BY currency, pivot_currency, rate_micros, rate_text '
      'ORDER BY currency, pivot_currency',
      [paymentId],
    );
    return [
      for (final r in rows)
        TicketTenderRow(
          amountInCents: (r['total'] as int?) ?? 0,
          currency: (r['currency'] as String?) ?? '',
          rateMicros: (r['rate_micros'] as int?) ?? 1000000,
          pivotCurrency:
              (r['pivot_currency'] as String?) ??
              (r['currency'] as String?) ??
              '',
          rateText: r['rate_text'] as String?,
          roundingInCents: (r['rounding'] as int?) ?? 0,
        ),
    ];
  }

  /// Le paiement, avec le caissier et l'appareil stampés à l'encaissement.
  Future<TicketPaymentRow?> findPayment(String paymentId) async {
    final rows = await _db.query(
      'payments',
      columns: const [
        'id',
        'student_id',
        'academic_year_id',
        'paid_at',
        'cashier_first_name',
        'cashier_last_name',
        // L'encaisseur attribué par le SERVEUR (v29). Il descend là où les
        // `cashier_*` ne descendent pas — c'est le seul nom disponible sur un
        // versement encaissé depuis une autre caisse.
        'collected_by_name',
        // Le payeur (v43) : descend et hydrate une ligne inconnue, donc
        // disponible partout, pas seulement sur le poste d'encaissement.
        'payer_first_name',
        'payer_last_name',
        'payer_middle_name',
        'payer_phone_number',
        // L'UUID de la pièce scellée (v19). C'est LUI qui dit si le ticket est
        // provisoire — affirmativement, cf. `TicketReceiptModel.isProvisional`.
        'receipt_id',
        'device_id',
        'sync_status',
        // Guichet v2 (v207) : le moyen et, pour un mobile money, l'opérateur
        // et la référence ; le lien du payeur ; la monnaie rendue.
        'method',
        'mobile_money_operator',
        'external_reference',
        'payer_relationship',
        'change_given',
      ],
      where: 'id = ?',
      whereArgs: [paymentId],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final r = rows.first;
    return TicketPaymentRow(
      id: r['id'] as String,
      studentId: r['student_id'] as String,
      academicYearId: r['academic_year_id'] as String?,
      paidAt: (r['paid_at'] as String?) ?? '',
      cashierFirstName: r['cashier_first_name'] as String?,
      cashierLastName: r['cashier_last_name'] as String?,
      collectedByName: r['collected_by_name'] as String?,
      payerFirstName: r['payer_first_name'] as String?,
      payerLastName: r['payer_last_name'] as String?,
      payerMiddleName: r['payer_middle_name'] as String?,
      payerPhoneNumber: r['payer_phone_number'] as String?,
      receiptId: r['receipt_id'] as String?,
      deviceId: r['device_id'] as String?,
      syncStatus: (r['sync_status'] as String?) ?? 'PENDING_SYNC',
      method: r['method'] as String?,
      mobileMoneyOperator: r['mobile_money_operator'] as String?,
      externalReference: r['external_reference'] as String?,
      payerRelationship: r['payer_relationship'] as String?,
      changeGiven: [
        for (final line in PaymentLocalModel.decodeChangeGiven(
          r['change_given'],
        ))
          line.money,
      ],
    );
  }

  /// Répartition ligne à ligne, dans l'ordre d'écriture — c'est une **saisie**
  /// du guichet (A-2), pas un calcul : elle s'imprime telle quelle.
  ///
  /// ## Le libellé imprimé : le NOM du frais, le titre de sa nature, le libellé
  ///
  /// Le papier porte d'abord le nom que l'école a donné au frais
  /// (`ref_fee_items`, « Frais de scolarité »), le même qu'à l'écran — arbitrage
  /// du 2026-12-28. Le frais se retrouve par la créance réglée, sinon par son
  /// tarif. Une créance sans frais connu garde le titre de sa nature.
  ///
  /// Ce titre se lit dans `ref_fee_code_sections` — « le titre que l'école donne à chaque
  /// nature de frais » —, qui est indexée par `(school_id, code)` et ne porte
  /// donc **aucune fraction**.
  ///
  /// ⚠️ **Avec repli sur le libellé gelé, et le repli n'est pas une
  /// précaution.** Cette table n'est remplie que par le module Configuration :
  /// son propre commentaire de schéma constate que « le cache est froid pour un
  /// caissier ». Sur une tablette où personne n'y est passé, elle est **vide**.
  /// Le papier garde alors `organisation materiels examens - 1/3`, ce qui reste
  /// juste — là où un ticket qui ne nommerait plus le frais ne le serait pas.
  ///
  /// ⚠️ **Et surtout : on ne découpe RIEN sur le tiret.** « Frais mi-parcours -
  /// session 2 » y perdrait sa moitié utile, et rien ne distingue ce tiret-là
  /// d'un séparateur de tranche. Une troncature serait un défaut silencieux sur
  /// un papier remis à une famille.
  ///
  /// Le **code de tranche** (`(OM1)`) ne s'imprime plus : il était composé ici
  /// pour distinguer deux versements sur deux tranches d'un même minerval, et
  /// le porteur a arbitré que le nom du frais suffit sur un reçu.
  ///
  /// ⚠️ **`LEFT JOIN`, jamais `JOIN`** : le tarif comme le titre peuvent avoir
  /// quitté l'appareil, et perdre une ligne de répartition sur un ticket, c'est
  /// remettre à une famille un papier dont le détail ne fait plus la somme.
  ///
  /// ## Une ligne par (frais, devise), et pourquoi ce regroupement existe
  ///
  /// Deux frais d'une même nature portent deux noms : ils font deux lignes. Sans
  /// frais connu, c'est la nature qui regroupe.
  ///
  /// Retirer le code de tranche sans regrouper faisait sortir **trois lignes
  /// identiques** quand un versement solde trois tranches d'un même frais —
  /// pire qu'avant, puisque `(OM1)` était précisément ce qui les distinguait.
  /// Rien ne l'interdit en base : `payment_allocations` n'a aucune contrainte
  /// d'unicité sur `(payment_id, fee_code)`, et payer plusieurs tranches d'un
  /// coup est le geste nominal du guichet.
  ///
  /// ⚠️ **La devise entre dans la clé.** Grouper sur le seul code additionnerait
  /// des francs et des dollars — « le chiffre qui n'est l'argent de personne »
  /// que ce gabarit refuse partout ailleurs.
  ///
  /// ⚠️ **Le libellé retenu est le PREMIER du groupe, et « premier » est
  /// défini.** Deux tranches sans titre de section peuvent porter deux libellés
  /// figés différents (« … - 1/3 », « … - 2/3 »). Un `GROUP BY` SQL rendrait
  /// alors la valeur d'une ligne quelconque : le ticket étant **librement
  /// réimprimable**, deux tirages du même versement porteraient deux intitulés
  /// différents, sur des papiers qu'une famille garde côte à côte. D'où un tri
  /// **total** — `rowid` pour l'ordre d'écriture, `id` pour le rendre strict —
  /// et un regroupement écrit en Dart, où le choix se lit.
  ///
  /// L'école est résolue par sous-requête sur `ref_school` — cache mono-ligne,
  /// même lecture que partout ailleurs dans ce DAO.
  ///
  /// **Sans les lignes de transfert** d'une correction de niveau, **ni les
  /// lignes de report** (`revision_id`) **ou de remboursement**
  /// (`refund_due_id`) d'une révision de frais (Finances v2) : le ticket
  /// imprime ce que le guichet a reçu, et une réimpression après une
  /// correction ou une révision doit ressortir le même papier. Ces lignes
  /// comptent dans les soldes, pas sur le reçu.
  Future<List<TicketAllocationRow>> findAllocations(String paymentId) async {
    final rows = await _db.rawQuery(
      '''
      SELECT pa.fee_code,
             pa.currency,
             pa.amount_in_cents,
             fi.id AS fee_item_id,
             COALESCE(
               NULLIF(TRIM(fi.name), ''),
               NULLIF(TRIM(s.label), ''),
               NULLIF(TRIM(pa.student_charge_label), ''),
               pa.fee_code
             ) AS label
      FROM payment_allocations pa
      LEFT JOIN student_charges sc ON sc.id = pa.student_charge_id
      LEFT JOIN ref_fee_tariffs ft ON ft.id = pa.fee_tariff_id
      LEFT JOIN ref_fee_items fi
        ON fi.id = COALESCE(sc.fee_item_id, ft.fee_item_id)
       AND TRIM(fi.name) <> ''
      LEFT JOIN ref_fee_code_sections s
        ON UPPER(s.code) = UPPER(pa.fee_code)
       AND s.school_id = (SELECT id FROM ref_school LIMIT 1)
      WHERE pa.payment_id = ?
        AND pa.level_correction_id IS NULL
        AND pa.revision_id IS NULL
        AND pa.refund_due_id IS NULL
      ORDER BY pa.rowid, pa.id
      ''',
      [paymentId],
    );

    // Regroupement en Dart plutôt qu'en SQL, pour que le choix du libellé soit
    // EXPLICITE : un `GROUP BY` rendrait, pour une colonne non agrégée, la
    // valeur d'une ligne quelconque du groupe — c'est-à-dire un libellé
    // non déterministe.
    final grouped = <String, TicketAllocationRow>{};
    for (final r in rows) {
      final feeCode = (r['fee_code'] as String?) ?? '';
      final currency = (r['currency'] as String?) ?? '';
      final feeItemId = r['fee_item_id'] as String?;
      final key = '${feeItemId ?? feeCode}|$currency';
      final amount = (r['amount_in_cents'] as int?) ?? 0;
      final existing = grouped[key];
      grouped[key] = TicketAllocationRow(
        feeCode: feeCode,
        feeItemId: feeItemId,
        // Le PREMIER libellé du groupe, dans l'ordre où la requête les rend —
        // lequel est total (`rowid, id`), donc reproductible.
        label: existing?.label ?? ((r['label'] as String?) ?? ''),
        amountInCents: (existing?.amountInCents ?? 0) + amount,
        currency: currency,
      );
    }
    return grouped.values.toList(growable: false);
  }

  /// Les versements **antérieurs** de l'élève sur l'année, du plus récent au
  /// plus ancien, une ligne par (versement, devise reçue).
  ///
  /// Lu sur `payment_tenders` comme [findTenders], et pour la même raison :
  /// l'historique se relit sous « Montant reçu » et se recompte avec lui.
  /// L'alimenter depuis `payment_allocations` ferait diverger deux colonnes de
  /// la même pièce le jour où un franc règle un dollar.
  ///
  /// ## Les trois filtres, et ce que chacun empêche d'imprimer
  ///
  /// - **[excludePaymentId]** : le versement courant occupe déjà tout le ticket
  ///   au-dessus. Le rappeler ici ferait compter deux fois le même argent au
  ///   parent qui additionne.
  /// - **en vigueur** (`PaymentInForceSql.inForce`) : une extourne, ou un
  ///   versement qu'une correction écarte, ne compte plus dans les soldes
  ///   (c'est la règle de `finance_ledger_read_dao`), et l'imprimer ferait
  ///   croire à un argent encore acquis. Elle est **omise**, pas barrée : le
  ///   papier n'a pas la typographie qui distinguerait les deux.
  /// - **l'année** : `academic_year_id IS NULL OR = ?`, exactement la règle que
  ///   `PaymentsOfflineFirstRepository` applique à l'écran. Un versement sans
  ///   année compte dans TOUTES les années ; l'égalité stricte en perdrait, et
  ///   le papier annoncerait un cumul plus petit que celui affiché au même
  ///   instant.
  ///
  /// ⚠️ **`JOIN`, pas `LEFT JOIN`** — l'inverse de [findAllocations], et c'est
  /// délibéré. Un versement sans ligne de tiroir n'existe pas (backfill v41) ;
  /// s'il en existait un, la jointure externe imprimerait une date sans montant,
  /// c'est-à-dire une ligne qu'aucun parent ne peut lire.
  ///
  /// Liste vide quand l'année est inconnue : sans elle on ne sait pas de quel
  /// historique on parle, et un cumul toutes années confondues n'est confirmé
  /// par aucun écran. Le ticket omet alors le bloc, ce qu'il sait faire.
  Future<List<TicketHistoryRow>> findPaymentHistory({
    required String studentId,
    required String? academicYearId,
    required String excludePaymentId,
  }) async {
    // Aucun `null` en argument lié : l'année absente sort ICI, avant la
    // requête, plutôt que de voyager jusqu'au pilote.
    if (academicYearId == null || academicYearId.isEmpty) {
      return const <TicketHistoryRow>[];
    }

    final rows = await _db.rawQuery(
      '''
      SELECT p.id AS payment_id,
             p.paid_at AS paid_at,
             t.currency AS currency,
             SUM(t.amount_in_cents) AS total
      FROM payments p
      JOIN payment_tenders t ON t.payment_id = p.id
      WHERE p.student_id = ?
        AND p.id <> ?
        AND ${PaymentInForceSql.inForce('p')}
        AND (p.academic_year_id IS NULL OR p.academic_year_id = ?)
      GROUP BY p.id, t.currency
      ORDER BY p.paid_at DESC, p.id DESC, t.currency ASC
      ''',
      [studentId, excludePaymentId, academicYearId],
    );

    return [
      for (final r in rows)
        TicketHistoryRow(
          paymentId: (r['payment_id'] as String?) ?? '',
          paidAt: (r['paid_at'] as String?) ?? '',
          amountInCents: (r['total'] as int?) ?? 0,
          currency: (r['currency'] as String?) ?? '',
        ),
    ];
  }

  /// Les imputations des **autres** versements en vigueur de l'élève, avec
  /// leur instant (audit FAC-16).
  ///
  /// Le ticket s'arrête à son versement : ce qui a été payé APRÈS lui ne doit
  /// ni réduire le solde qu'il imprime, ni grossir son historique. La coupure
  /// se fait en Dart, sur des instants lus — pas en SQL sur des chaînes, dont
  /// l'ordre ne suit pas l'ordre du temps dès qu'une fraction de seconde est
  /// présente d'un côté et pas de l'autre.
  ///
  /// Les lignes de transfert (correction de niveau) sont comprises : elles
  /// comptent dans le payé d'une créance.
  Future<List<TicketOtherAllocationRow>> findOtherAllocations({
    required String studentId,
    required String excludePaymentId,
  }) async {
    final rows = await _db.rawQuery(
      '''
      SELECT p.id AS payment_id,
             p.paid_at AS paid_at,
             a.student_charge_id AS charge_id,
             a.amount_in_cents AS amount
      FROM payments p
      JOIN payment_allocations a ON a.payment_id = p.id
      WHERE p.student_id = ?
        AND p.id <> ?
        AND a.student_charge_id IS NOT NULL
        AND ${PaymentInForceSql.inForce('p')}
      ''',
      [studentId, excludePaymentId],
    );
    return [
      for (final r in rows)
        TicketOtherAllocationRow(
          paymentId: (r['payment_id'] as String?) ?? '',
          paidAt: (r['paid_at'] as String?) ?? '',
          chargeId: (r['charge_id'] as String?) ?? '',
          amountInCents: (r['amount'] as int?) ?? 0,
        ),
    ];
  }

  /// Retient qu'un papier est SORTI pour ce versement.
  ///
  /// Écrit **uniquement** après une impression thermique réussie : c'est le seul
  /// signal qui prouve qu'un ticket existe physiquement. Le repli PDF, lui, rend
  /// la main dès que le spouleur a accepté le document — le caissier peut encore
  /// annuler la boîte système ou choisir « Enregistrer en PDF », et marquer sur
  /// ce signal-là déclarerait imprimé un ticket qui n'a jamais été tiré.
  ///
  /// Purement local : jamais poussé, jamais descendu. « Ce poste a servi le
  /// papier » est un fait d'appareil.
  Future<void> markTicketPrinted(String paymentId, DateTime at) async {
    await _db.update(
      'payments',
      {'ticket_printed_at': at.millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [paymentId],
    );
  }

  /// Quand un ticket est sorti de CE poste pour ce versement, `null` si aucun.
  ///
  /// C'est la DERNIÈRE impression, pas la première : `markTicketPrinted`
  /// réécrit l'horodatage à chaque tirage réussi. Depuis que la réimpression
  /// est libre, la ligne d'écran ne demande plus « peut-on imprimer ? » mais
  /// « qu'est-ce que je dis au caissier ? » — et la date est la réponse.
  ///
  /// Rend `null` quand la ligne est introuvable : le geste reste offert, et
  /// l'écran dira simplement qu'aucun papier n'est connu.
  Future<DateTime?> findTicketPrintedAt(String paymentId) async {
    final rows = await _db.query(
      'payments',
      columns: const ['ticket_printed_at'],
      where: 'id = ?',
      whereArgs: [paymentId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final at = rows.first['ticket_printed_at'] as int?;
    return at == null ? null : DateTime.fromMillisecondsSinceEpoch(at);
  }

  /// Une correction en cours ou acquise vise-t-elle ce versement ?
  ///
  /// Le versement sort alors des soldes, et son papier sera le ticket
  /// d'annulation s'il en faut un (continuité des tickets RC) : un ticket de
  /// caisse imprimé à côté donnerait deux papiers au même numéro.
  Future<bool> hasLiveCorrection(String paymentId) async {
    final live = [
      PaymentCorrectionStatus.pending,
      PaymentCorrectionStatus.applied,
      PaymentCorrectionStatus.localOnly,
    ].map((s) => s.dbValue).toList();
    final rows = await _db.query(
      'payment_corrections',
      columns: const ['id'],
      where:
          'payment_id = ? AND status IN (${List.filled(live.length, '?').join(', ')})',
      whereArgs: [paymentId, ...live],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Le frais de chaque créance de l'élève, id de créance → frais : la même
  /// règle que [findAllocations], pour que le solde nomme et regroupe comme la
  /// répartition. Une créance sans frais connu n'y est pas.
  Future<Map<String, ({String id, String name})>> feeItemsByCharge(
    String studentId,
  ) async {
    final rows = await _db.rawQuery(
      '''
      SELECT sc.id AS charge_id, fi.id AS fee_item_id, TRIM(fi.name) AS name
      FROM student_charges sc
      LEFT JOIN ref_fee_tariffs ft ON ft.id = sc.fee_tariff_id
      JOIN ref_fee_items fi
        ON fi.id = COALESCE(sc.fee_item_id, ft.fee_item_id)
       AND TRIM(fi.name) <> ''
      WHERE sc.student_id = ?
      ''',
      [studentId],
    );
    return {
      for (final r in rows)
        r['charge_id'] as String: (
          id: r['fee_item_id'] as String,
          name: r['name'] as String,
        ),
    };
  }

  /// Les titres de nature de frais de l'école, `code` en MAJUSCULES → libellé.
  ///
  /// Même source que la répartition (`ref_fee_code_sections`), et pour la même
  /// raison : le solde détaillé doit nommer les frais **exactement comme** la
  /// ventilation juste au-dessus. Deux noms pour un même code sur le même
  /// papier feraient chercher au parent la différence entre eux.
  ///
  /// Table vide ⇒ carte vide, et l'appelant retombe sur le libellé de la
  /// créance. Elle n'est peuplée que par Configuration : cf. la note de
  /// [findAllocations].
  Future<Map<String, String>> feeSectionTitles() async {
    final rows = await _db.rawQuery(
      'SELECT code, label FROM ref_fee_code_sections '
      'WHERE school_id = (SELECT id FROM ref_school LIMIT 1)',
    );
    return {
      for (final r in rows)
        if (((r['code'] as String?) ?? '').trim().isNotEmpty &&
            ((r['label'] as String?) ?? '').trim().isNotEmpty)
          (r['code'] as String).trim().toUpperCase(): (r['label'] as String)
              .trim(),
    };
  }

  /// Identité de l'élève. `matriculation_number` est NULL hors ligne par
  /// construction — il est attribué à l'ACK.
  Future<TicketStudentRow?> findStudent(String studentId) async {
    final rows = await _db.query(
      'students',
      columns: const [
        'first_name',
        'last_name',
        'surname',
        'matriculation_number',
      ],
      where: 'id = ?',
      whereArgs: [studentId],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final r = rows.first;
    return TicketStudentRow(
      firstName: (r['first_name'] as String?) ?? '',
      lastName: (r['last_name'] as String?) ?? '',
      surname: r['surname'] as String?,
      matriculationNumber: r['matriculation_number'] as String?,
    );
  }

  /// Le matricule de l'élève pour **l'année du versement**, `null` quand il
  /// n'est pas connu.
  ///
  /// ⚠️ Lu sur `enrollments`, pas sur `students` : ce matricule appartient à
  /// l'INSCRIPTION. Un élève réinscrit en a un par année, et imprimer celui
  /// d'une autre année mettrait sur le papier un niveau qui n'est plus le sien.
  ///
  /// ## Le tri est TOTAL, et ce n'est pas une précaution
  ///
  /// `(élève, année)` peut rendre plusieurs lignes — une inscription annulée et
  /// celle qui vit. Le ticket étant **librement réimprimable**, deux tirages du
  /// même versement porteraient sinon deux matricules différents, sur des
  /// papiers qu'une famille garde côte à côte. `status` écarte l'annulée,
  /// `updated_at` départage, `id` rend le tri strict.
  ///
  /// `null` dès que l'année est inconnue : sans elle on ne sait pas de quelle
  /// inscription on parle, et le gabarit tait alors la ligne — ce qu'il sait
  /// faire. Sortie AVANT la requête, pour qu'aucun `null` ne voyage en argument
  /// lié.
  Future<String?> findAnnualMatriculationNumber({
    required String studentId,
    required String? academicYearId,
  }) async {
    if (academicYearId == null || academicYearId.isEmpty) return null;

    final rows = await _db.rawQuery(
      '''
      SELECT annual_matriculation_number AS number
      FROM enrollments
      WHERE student_id = ? AND academic_year_id = ?
      ORDER BY (status = 'CANCELLED') ASC, updated_at DESC, id ASC
      LIMIT 1
      ''',
      [studentId, academicYearId],
    );
    if (rows.isEmpty) return null;
    final number = (rows.first['number'] as String?)?.trim();
    return (number != null && number.isNotEmpty) ? number : null;
  }

  /// En-tête complet de l'établissement (zone Z1). `null` tant que le
  /// référentiel n'a pas été pullé.
  ///
  /// Les six colonnes sont lues d'un coup parce que l'en-tête les imprime toutes
  /// : la requête ne coûte pas plus, et un champ oublié ici ne se verrait qu'au
  /// papier, sur une ligne manquante que rien ne signale.
  Future<TicketSchoolRow?> findSchool() async {
    final rows = await _db.query(
      'ref_school',
      columns: const [
        'name',
        'address',
        'municipality',
        'city',
        'email',
        'phone',
        'till_phone',
      ],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final r = rows.first;
    return TicketSchoolRow(
      name: (r['name'] as String?) ?? '',
      address: r['address'] as String?,
      municipality: r['municipality'] as String?,
      city: r['city'] as String?,
      email: r['email'] as String?,
      phone: r['phone'] as String?,
      tillPhone: r['till_phone'] as String?,
    );
  }

  /// Nom de la classe de l'élève sur l'année. `null` si le roster n'a pas été
  /// pullé — cas courant sur une tablette fraîche.
  ///
  /// La classe est **composée**, jamais lue brute dans le miroir : un transfert
  /// saisi hors ligne n'a pas encore repositionné `ref_classroom_members`, mais
  /// il fait déjà autorité partout ailleurs (roster, fiche élève, recherche).
  /// Sans cette composition, le ticket imprimerait l'ancienne classe pendant que
  /// tous les écrans affichent la nouvelle — deux vérités contradictoires sur la
  /// même tablette, dont l'une est remise sur papier.
  ///
  /// Même expression que `ClassroomLocalDataSource`, à dessein : c'est elle qui
  /// définit « la classe d'un élève » dans cette application.
  Future<String?> findClassroomName({
    required String studentId,
    String? academicYearId,
  }) async {
    // Un élève désactivé paie encore : son ticket garde sa classe.
    final where = StringBuffer(
      'm.student_id = ? AND '
      '${EnrollmentSuspensionSql.activeOrSuspendedCurrent('m')}',
    );
    final args = <Object?>[studentId];
    if (academicYearId != null && academicYearId.isNotEmpty) {
      where.write(' AND m.academic_year_id = ?');
      args.add(academicYearId);
    }

    final rows = await _db.rawQuery('''
      SELECT c.name AS name
      FROM ref_classroom_members m
      JOIN ref_classrooms c ON c.id = COALESCE(
        (SELECT t.to_classroom_id FROM classroom_transfers t
           WHERE t.student_id = m.student_id
             AND t.academic_year_id = m.academic_year_id
             AND t.sync_status <> 'SYNCED'
           ORDER BY t.transferred_at DESC LIMIT 1),
        m.classroom_id
      )
      WHERE $where
      ORDER BY m.updated_at DESC
      LIMIT 1
    ''', args);

    if (rows.isEmpty) return null;
    return (rows.first['name'] as String?)?.trim();
  }
}

class TicketPaymentRow {
  final String id;
  final String studentId;
  final String? academicYearId;
  final String paidAt;
  final String? cashierFirstName;
  final String? cashierLastName;

  /// L'encaisseur tel que le SERVEUR l'attribue (v29), distinct des `cashier_*`
  /// que ce poste a stampés au guichet.
  final String? collectedByName;

  final String? payerFirstName;
  final String? payerLastName;
  final String? payerMiddleName;
  final String? payerPhoneNumber;

  /// UUID de la pièce scellée (v19). `null` = pas encore scellée.
  final String? receiptId;

  final String? deviceId;
  final String syncStatus;

  /// Guichet v2 : le moyen (`MOBILE_MONEY`…), l'opérateur et la référence d'un
  /// mobile money, le lien du payeur (valeurs de fil), la monnaie rendue.
  final String? method;
  final String? mobileMoneyOperator;
  final String? externalReference;
  final String? payerRelationship;
  final List<Money> changeGiven;

  const TicketPaymentRow({
    required this.id,
    required this.studentId,
    this.academicYearId,
    required this.paidAt,
    this.cashierFirstName,
    this.cashierLastName,
    this.collectedByName,
    this.payerFirstName,
    this.payerLastName,
    this.payerMiddleName,
    this.payerPhoneNumber,
    this.receiptId,
    this.deviceId,
    required this.syncStatus,
    this.method,
    this.mobileMoneyOperator,
    this.externalReference,
    this.payerRelationship,
    this.changeGiven = const [],
  });

  /// Nom affichable du caissier — les `cashier_*` stampés ICI d'abord, **puis
  /// l'attribution serveur**.
  ///
  /// Le repli n'est pas cosmétique : le patch de pull ne touche jamais aux
  /// `cashier_*` (« ce que ce poste a imprimé sur le ticket ne se réécrit pas
  /// depuis le réseau »), si bien qu'un versement encaissé sur une AUTRE caisse
  /// n'en a aucun. Sans ce repli, son ticket sortirait sans caissier — or sur
  /// une pièce non scellée, l'imputabilité humaine remplace l'imputabilité
  /// cryptographique (RG-012-11), et un papier que personne ne signe ne
  /// s'arbitre pas en fin de journée.
  ///
  /// L'ordre compte : ce que ce poste a écrit fait autorité sur ce que le
  /// serveur a déduit, jamais l'inverse.
  String? get cashierFullName {
    final parts = [
      cashierFirstName?.trim(),
      cashierLastName?.trim(),
    ].where((p) => p != null && p.isNotEmpty).cast<String>();
    if (parts.isNotEmpty) return parts.join(' ');
    final attributed = collectedByName?.trim();
    return (attributed != null && attributed.isNotEmpty) ? attributed : null;
  }

  /// Nom composé du payeur — **`null`, jamais `''`**.
  ///
  /// C'est cette distinction que le gabarit lit pour escamoter le bloc payeur
  /// ENTIER : sur une pièce, une mention laissée vide se lit comme une mention
  /// effacée et invite à chercher ce qu'on aurait retiré.
  String? get payerFullName {
    final parts = [
      payerLastName?.trim(),
      payerMiddleName?.trim(),
      payerFirstName?.trim(),
    ].where((p) => p != null && p.isNotEmpty).cast<String>();
    return parts.isEmpty ? null : parts.join(' ');
  }

  /// Un versement mobile money (§2.5) : il imprime son opérateur et sa
  /// référence.
  bool get isMobileMoney =>
      PaymentMethod.fromApiValue(method?.trim()) == PaymentMethod.mobileMoney;

  /// Ce versement a-t-il quelqu'un à nommer comme payeur ?
  ///
  /// **Un téléphone seul suffit** : il a été tapé, donc il désigne quelqu'un.
  /// Même règle que le ticket de vente boutique, et il le faut — deux pièces du
  /// même acte qui divergent se paient au rapprochement de caisse.
  bool get hasPayer =>
      payerFullName != null || (payerPhoneNumber?.trim().isNotEmpty ?? false);
}

/// Une ligne de `payment_tenders`, telle que le ticket la lit.
class TicketTenderRow {
  final int amountInCents;
  final String currency;
  final int rateMicros;
  final String pivotCurrency;

  /// Le taux exact quand six décimales ne le tiennent pas (v208), sinon `null`.
  final String? rateText;

  /// L'arrondi déclaré au guichet v2, en centimes de francs ; 0 sans arrondi.
  final int roundingInCents;

  const TicketTenderRow({
    required this.amountInCents,
    required this.currency,
    required this.rateMicros,
    required this.pivotCurrency,
    this.rateText,
    this.roundingInCents = 0,
  });
}

class TicketAllocationRow {
  /// La nature du frais imputé, clé du regroupement. C'est elle qui désigne,
  /// dans le solde imprimé, les frais que CE versement a réglés.
  final String feeCode;

  /// Le frais de l'école, quand la tablette le connaît : il prime alors sur la
  /// nature pour regrouper et pour retrouver le solde.
  final String? feeItemId;

  final String label;
  final int amountInCents;

  /// La devise de CETTE imputation — elle solde une créance, donc une seule.
  final String currency;

  const TicketAllocationRow({
    required this.feeCode,
    this.feeItemId,
    required this.label,
    required this.amountInCents,
    required this.currency,
  });
}

/// Un versement antérieur de l'élève, une ligne par devise reçue.
///
/// **Plate, et pas déjà regroupée par versement** : le repliage en sacs de
/// monnaie appartient au repository, qui possède déjà `MoneyBag`. Le DAO rend
/// des lignes, l'ordre étant ce qu'il garantit — le plus récent d'abord, et
/// total (`paid_at`, puis `id`) pour que deux tirages du même ticket sortent
/// identiques.
class TicketHistoryRow {
  final String paymentId;

  /// `paid_at` brut, ISO-8601 **UTC** — la conversion en heure de guichet
  /// appartient au repository, qui la fait déjà pour le versement courant.
  final String paidAt;

  final int amountInCents;
  final String currency;

  const TicketHistoryRow({
    required this.paymentId,
    required this.paidAt,
    required this.amountInCents,
    required this.currency,
  });
}

class TicketStudentRow {
  final String firstName;
  final String lastName;
  final String? surname;
  final String? matriculationNumber;

  const TicketStudentRow({
    required this.firstName,
    required this.lastName,
    this.surname,
    this.matriculationNumber,
  });

  /// `NOM Post-nom Prénom` (zone Z2), dans l'ordre d'usage en RDC.
  String get fullName => [
    lastName.trim(),
    surname?.trim() ?? '',
    firstName.trim(),
  ].where((p) => p.isNotEmpty).join(' ');
}

class TicketSchoolRow {
  final String name;
  final String? address;
  final String? municipality;
  final String? city;
  final String? email;
  final String? phone;

  /// Le numéro de la CAISSE (v50). Imprimé sur sa propre ligne, nommée, à côté
  /// de [phone] qui devient « Tél. Promoteur » : un seul numéro nu laissait le
  /// parent deviner lequel appeler pour une question de paiement.
  final String? tillPhone;

  const TicketSchoolRow({
    required this.name,
    this.address,
    this.municipality,
    this.city,
    this.email,
    this.phone,
    this.tillPhone,
  });

  /// La ligne « ville » de l'en-tête — **la ville d'abord, la commune à défaut**.
  ///
  /// Remplace l'ancien `locality`, qui repliait les deux dans une ligne unique
  /// coiffant l'adresse. L'en-tête les sépare désormais : l'adresse a sa ligne,
  /// celle-ci porte la localité.
  ///
  /// ⚠️ **La priorité est inversée par rapport à l'ancien getter**, et c'est
  /// délibéré. L'en-tête demande « la ville » ; et `School.locality`, qui titre
  /// la bannière d'accueil, prend déjà la ville en premier. Les deux divergeaient
  /// : la même tablette pouvait imprimer « Ngaliema » et afficher « Kinshasa ».
  /// Le repli sur la commune reste, sans quoi une école qui ne renseigne que
  /// celle-ci perdrait sa localité — le référentiel autorise les deux.
  String? get locality {
    final town = city?.trim();
    if (town != null && town.isNotEmpty) return town;
    final commune = municipality?.trim();
    return (commune != null && commune.isNotEmpty) ? commune : null;
  }

  /// L'en-tête que tous les tickets de caisse impriment.
  TicketSchoolHeader toHeader() => TicketSchoolHeader(
    name: name,
    address: address,
    locality: locality,
    email: email,
    phone: phone,
    tillPhone: tillPhone,
  );
}

/// Une imputation d'un autre versement de l'élève (voir
/// [ProvisionalTicketDao.findOtherAllocations]).
class TicketOtherAllocationRow {
  final String paymentId;
  final String paidAt;
  final String chargeId;
  final int amountInCents;

  const TicketOtherAllocationRow({
    required this.paymentId,
    required this.paidAt,
    required this.chargeId,
    required this.amountInCents,
  });
}
