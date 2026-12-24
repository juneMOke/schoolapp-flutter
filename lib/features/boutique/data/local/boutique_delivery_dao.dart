import 'dart:convert';

import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_stock_dao.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_stock_sync_models.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les remises faites après la vente : la ligne, son compte remis et son
/// entrée de file, dans une seule transaction.
class BoutiqueDeliveryDao {
  final Database _db;

  const BoutiqueDeliveryDao(this._db);

  static const String aggregateType = 'BOUTIQUE_DELIVERY';

  /// Remet [quantities] (par ligne) et rend ce qui l'a vraiment été : jamais
  /// plus que le reste, rien sur une vente annulée ou inconnue. Un second appui
  /// ne remet donc pas deux fois.
  ///
  /// [served] : les quantités viennent d'une fiche lue au serveur. Une vente
  /// que ce poste n'a pas (année passée, autre guichet) se remet quand même.
  Future<Map<String, int>> record({
    required String saleId,
    required Map<String, int> quantities,
    required String Function() newId,
    required String schoolId,
    required String authorId,
    required String? authorName,
    required int nowMs,
    bool served = false,
  }) => _db.transaction((txn) async {
    final known = await txn.query(
      'boutique_sales',
      columns: const ['id'],
      where: 'id = ?',
      whereArgs: [saleId],
    );
    final lines = known.isEmpty && served
        ? [
            for (final e in quantities.entries)
              <String, Object?>{'id': e.key, 'remaining': e.value},
          ]
        : await txn.rawQuery(
            'SELECT l.id AS id, l.quantity - COALESCE(l.delivered_quantity, '
            'l.quantity) AS remaining FROM boutique_sale_lines l '
            'JOIN boutique_sales s ON s.id = l.sale_id '
            'WHERE s.id = ? AND s.school_id = ? AND s.cancelled_at IS NULL '
            'ORDER BY l.position ASC',
            [saleId, schoolId],
          );
    final at = boutiqueWireInstant(nowMs);
    final delivered = <String, int>{};
    final wire = <Map<String, dynamic>>[];
    for (final line in lines) {
      final lineId = line['id'] as String;
      final remaining = (line['remaining'] as num).toInt();
      final asked = quantities[lineId] ?? 0;
      final quantity = asked < remaining ? asked : remaining;
      if (quantity <= 0) continue;
      final id = newId();
      await txn.insert('boutique_sale_deliveries', {
        'id': id,
        'school_id': schoolId,
        'sale_id': saleId,
        'line_id': lineId,
        'quantity': quantity,
        'delivered_at': at,
        'delivered_by_name': authorName,
        'created_at': nowMs,
      });
      await txn.rawUpdate(
        'UPDATE boutique_sale_lines SET delivered_quantity = '
        'delivered_quantity + ? WHERE id = ?',
        [quantity, lineId],
      );
      delivered[lineId] = quantity;
      wire.add({
        'id': id,
        'saleId': saleId,
        'lineId': lineId,
        'quantity': quantity,
        'deliveredAt': at,
      });
    }
    if (wire.isEmpty) return delivered;
    await OutboxDao(txn).enqueue(
      OutboxEntry(
        id: newId(),
        aggregateType: aggregateType,
        aggregateId: saleId,
        operation: OutboxOperation.create,
        payload: jsonEncode({'authorId': authorId, 'deliveries': wire}),
        schoolId: schoolId,
        createdAt: nowMs,
      ),
    );
    return delivered;
  });

  Future<void> applyAck(
    BoutiqueLotResult result, {
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    await BoutiqueStockDao.applyLevelsIn(
      txn,
      result.stockLevels,
      schoolId: schoolId,
      nowMs: nowMs,
    );
    // Refusée puis relancée : son refus avait rendu l'article « à remettre ».
    final revived = await txn.query(
      'boutique_sale_deliveries',
      columns: const ['line_id', 'quantity'],
      where: "id = ? AND sync_status = 'SYNC_ERROR'",
      whereArgs: [result.id],
    );
    for (final row in revived) {
      await txn.rawUpdate(
        'UPDATE boutique_sale_lines SET delivered_quantity = MIN(quantity, '
        'delivered_quantity + ?) WHERE id = ?',
        [row['quantity'], row['line_id']],
      );
    }
    await txn.update(
      'boutique_sale_deliveries',
      {'sync_status': 'SYNCED', 'sync_error': null},
      where: 'id = ?',
      whereArgs: [result.id],
    );
  });

  /// Une remise refusée n'a pas eu lieu pour le serveur : l'article redevient
  /// « à remettre ». Rejouable sans la retirer deux fois.
  Future<void> markFailed(String id, String reason) =>
      _db.transaction((txn) async {
        final changed = await txn.update(
          'boutique_sale_deliveries',
          {'sync_status': 'SYNC_ERROR', 'sync_error': reason},
          where: "id = ? AND sync_status = 'PENDING_SYNC'",
          whereArgs: [id],
        );
        if (changed == 0) return;
        await txn.rawUpdate(
          'UPDATE boutique_sale_lines SET delivered_quantity = MAX(0, '
          'delivered_quantity - (SELECT quantity FROM boutique_sale_deliveries '
          'WHERE id = ?)) WHERE id = (SELECT line_id FROM '
          'boutique_sale_deliveries WHERE id = ?)',
          [id, id],
        );
      });
}
