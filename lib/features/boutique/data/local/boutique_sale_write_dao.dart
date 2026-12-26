import 'dart:convert';

import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_receipt_recovery_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_local_models.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_stock_dao.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_sale_sync_models.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Écriture d'une vente encaissée.
///
/// **Une seule transaction pour la vente, ses lignes et son entrée d'outbox.**
/// Si l'une des trois manquait, l'argent serait dans un état que rien ne
/// rattrape : une vente sans outbox ne partirait jamais, une entrée sans vente
/// pousserait un panier introuvable.
class BoutiqueSaleWriteDao {
  final Database _db;

  const BoutiqueSaleWriteDao(this._db);

  /// L'une de ces lignes de panier est déjà dans une vente.
  Future<bool> anySold(List<String> lineIds) async {
    if (lineIds.isEmpty) return false;
    final rows = await _db.query(
      'boutique_sale_lines',
      columns: const ['id'],
      where: 'id IN (${List.filled(lineIds.length, '?').join(', ')})',
      whereArgs: lineIds,
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Type d'agrégat de l'outbox. Le handler s'y abonne.
  static const String aggregateType = 'BOUTIQUE_SALE';

  Future<void> recordSale({
    required BoutiqueSaleLocalModel sale,
    required List<BoutiqueSaleLineLocalModel> lines,
    required BoutiqueSaleRequest request,
    required String outboxEntryId,
    required String schoolId,
    required int nowMs,
    List<BoutiqueSaleTenderLocalModel> tenders = const [],
  }) async {
    await _db.transaction((txn) async {
      await txn.insert(
        'boutique_sales',
        sale.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      for (final line in lines) {
        await txn.insert(
          'boutique_sale_lines',
          line.toMap(),
          // Une ligne déjà vendue refuse la vente entière.
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      }
      // Les lignes d'encaissement dans la MÊME transaction que la vente et son
      // panier : une vente enregistrée sans ce qui est entré dans le tiroir se
      // relirait comme un encaissement dans la devise du catalogue, et la caisse
      // du soir ne retomberait pas.
      for (final tender in tenders) {
        await txn.insert(
          'boutique_sale_tenders',
          tender.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await OutboxDao(txn).enqueue(
        OutboxEntry(
          id: outboxEntryId,
          aggregateType: aggregateType,
          aggregateId: sale.id,
          operation: OutboxOperation.create,
          payload: jsonEncode(request.toJson()),
          // ⚠️ Sans `schoolId`, l'entrée devient inéligible au flush scopé
          // école — seul rempart contre un rejeu inter-établissement après
          // reconnexion sur une tablette réaffectée.
          schoolId: schoolId,
          createdAt: nowMs,
        ),
      );
    });
  }

  /// Applique l'ACK du serveur : la vente passe `SYNCED` et reçoit son reçu.
  ///
  /// **Le numéro et l'identifiant d'archive viennent de `documents[]`**, pas du
  /// seul `sale.receiptDocumentId` : le contrat autorise l'un sans l'autre, et
  /// s'en remettre au second a déjà valu un ACK qui annonçait un reçu sans
  /// moyen de le retrouver.
  ///
  /// Un ACK **sans document** n'est pas un échec : la vente est enregistrée
  /// côté serveur. La marque « reçu manquant » est posée dans la même
  /// transaction, et réclamera le scellé sans geste du guichet.
  Future<void> applySaleAck(
    String saleId,
    BoutiqueSaleResponse ack, {
    required int nowMs,
  }) => _db.transaction((txn) async {
    // Un ACK rejoué peut taire ce qu'un pull a déjà posé (numéro, jour
    // d'émission, QR). Une valeur absente n'écrase donc JAMAIS une valeur
    // connue — sauf si l'ACK désigne une autre pièce.
    final kept = await _receiptOf(txn, saleId);
    final ackDocumentId = _nonEmpty(ack.receiptDocumentId);
    final keep =
        kept != null &&
        (ackDocumentId == null || ackDocumentId == kept['receipt_document_id']);
    String? merged(String? fresh, String column) =>
        _nonEmpty(fresh) ?? (keep ? kept[column] as String? : null);
    final number = merged(ack.receiptNumber, 'receipt_number');

    await txn.update(
      'boutique_sales',
      {
        'sync_status': 'SYNCED',
        'sync_error': null,
        'synced_at': nowMs,
        'receipt_document_id': merged(ackDocumentId, 'receipt_document_id'),
        'receipt_number': number,
        'receipt_emitted_on': merged(
          ack.receiptEmittedOn,
          'receipt_emitted_on',
        ),
        'receipt_verification_url': merged(
          ack.receiptVerificationUrl,
          'receipt_verification_url',
        ),
        'updated_at': nowMs,
        'sold_at': ?ack.soldAt,
      },
      where: 'id = ?',
      whereArgs: [saleId],
    );

    // Le stock d'après la vente, dans la même transaction que son passage à
    // SYNCED : sans cela la vente compterait deux fois, ou pas du tout.
    final schoolId = await _schoolOf(txn, saleId);
    if (schoolId != null) {
      await BoutiqueStockDao.applyLevelsIn(
        txn,
        ack.stockLevels,
        schoolId: schoolId,
        nowMs: nowMs,
      );
    }
    for (final entry in ack.deliveredByLine.entries) {
      await txn.rawUpdate(
        // Les remises de ce poste encore en file restent acquises.
        'UPDATE boutique_sale_lines SET delivered_quantity = MIN(quantity, '
        '? + (SELECT COALESCE(SUM(d.quantity), 0) '
        'FROM boutique_sale_deliveries d '
        'WHERE d.line_id = boutique_sale_lines.id '
        "AND d.sync_status = 'PENDING_SYNC')) "
        'WHERE id = ? AND sale_id = ?',
        [entry.value, entry.key, saleId],
      );
    }

    // Le prix que le catalogue serveur disait, ligne par ligne. Conservé même
    // quand il coïncide : il permet de relire une vente sans rejouer un
    // catalogue qui a pu bouger depuis.
    for (final divergence in ack.divergences) {
      final lineId = divergence.lineId;
      final catalogPrice = divergence.catalogPriceInCents;
      if (lineId == null || catalogPrice == null) continue;
      await txn.update(
        'boutique_sale_lines',
        {'catalog_price_in_cents': catalogPrice},
        where: 'id = ?',
        whereArgs: [lineId],
      );
    }

    // Aucun numéro, ni rapporté ni déjà connu : le ticket attendrait pour
    // toujours. La marque le réclamera.
    if (number == null) {
      await BoutiqueReceiptRecoveryDao.markMissingIn(
        txn,
        saleId: saleId,
        nowMs: nowMs,
      );
    }
  });

  static Future<String?> _schoolOf(DatabaseExecutor txn, String saleId) async {
    final rows = await txn.query(
      'boutique_sales',
      columns: const ['school_id'],
      where: 'id = ?',
      whereArgs: [saleId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['school_id'] as String?;
  }

  static Future<Map<String, Object?>?> _receiptOf(
    DatabaseExecutor txn,
    String saleId,
  ) async {
    final rows = await txn.query(
      'boutique_sales',
      columns: const [
        'receipt_document_id',
        'receipt_number',
        'receipt_emitted_on',
        'receipt_verification_url',
      ],
      where: 'id = ?',
      whereArgs: [saleId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Pose sur une vente le reçu que la **réclamation** vient d'obtenir.
  ///
  /// Distincte de [applySaleAck], et la distinction n'est pas cosmétique :
  /// celle-ci ne touche **ni** `sync_status`, **ni** `sync_error`, **ni**
  /// `synced_at`. La vente est déjà partie et déjà acquittée ; seule sa pièce
  /// arrive en retard. Réutiliser le chemin de l'ACK ferait réécrire l'état de
  /// synchro d'une vente dont la synchro n'est pas en cause.
  ///
  /// ⚠️ **Un champ absent n'écrase JAMAIS un champ connu.** Le numéro ne voyage
  /// que dans un `Content-Disposition` que le contrat ne documente sur aucune
  /// route : si le serveur ne le pose pas, la réclamation rend `null`. Écrire ce
  /// `null` effacerait le numéro qu'un ACK antérieur avait posé — une
  /// réclamation ne peut qu'**ajouter**.
  Future<void> applyClaimedReceipt(
    String saleId, {
    required int nowMs,
    String? documentId,
    String? documentNumber,
    String? emittedOn,
    String? verificationUrl,
  }) async {
    final claimed = <String, Object?>{
      if ((documentId ?? '').trim().isNotEmpty)
        'receipt_document_id': documentId!.trim(),
      if ((documentNumber ?? '').trim().isNotEmpty)
        'receipt_number': documentNumber!.trim(),
      if ((emittedOn ?? '').trim().isNotEmpty)
        'receipt_emitted_on': emittedOn!.trim(),
      if ((verificationUrl ?? '').trim().isNotEmpty)
        'receipt_verification_url': verificationUrl!.trim(),
    };
    // Rien d'exploitable : on ne bouge pas `updated_at` pour une non-écriture,
    // sinon la vente paraîtrait avoir changé alors que rien n'a changé.
    if (claimed.isEmpty) return;

    await _db.update(
      'boutique_sales',
      {...claimed, 'updated_at': nowMs},
      where: 'id = ?',
      whereArgs: [saleId],
    );
  }

  /// Bascule une vente en échec **terminal**, avec la raison.
  ///
  /// Le montant reste lisible en local : l'argent reçu n'est jamais « reperdu »
  /// parce que le serveur l'a refusé.
  Future<void> markSaleFailed(String saleId, String reason) => _db.update(
    'boutique_sales',
    {'sync_status': 'SYNC_ERROR', 'sync_error': reason},
    where: 'id = ?',
    whereArgs: [saleId],
  );
}
