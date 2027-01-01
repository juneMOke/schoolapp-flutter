import 'dart:convert';

import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_stock_sync_models.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/pending_stock.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Le stock de la boutique : les niveaux du serveur, et par-dessus ce que ce
/// poste n'a pas encore envoyé.
class BoutiqueStockDao {
  final Database _db;

  const BoutiqueStockDao(this._db);

  static const String gestureAggregate = 'BOUTIQUE_STOCK_GESTURE';

  /// Écrit des niveaux servis. Une version plus ancienne que celle déjà connue
  /// est ignorée : un accusé et une page du flux peuvent se croiser.
  static Future<int> applyLevelsIn(
    DatabaseExecutor on,
    List<StockLevelDto> levels, {
    required String schoolId,
    required int nowMs,
  }) async {
    if (levels.isEmpty) return 0;
    final batch = on.batch();
    for (final level in levels) {
      batch.rawInsert(
        'INSERT INTO boutique_stock_levels (school_id, product_id, size, '
        'on_hand, reserved, overdrawn, opened, counted_at, version, updated_at)'
        ' VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?) '
        'ON CONFLICT(school_id, product_id, size) DO UPDATE SET '
        'on_hand = excluded.on_hand, reserved = excluded.reserved, '
        'overdrawn = excluded.overdrawn, opened = excluded.opened, '
        'counted_at = excluded.counted_at, version = excluded.version, '
        'updated_at = excluded.updated_at '
        'WHERE excluded.version >= boutique_stock_levels.version',
        [
          schoolId,
          level.productId,
          level.size ?? '',
          level.onHand,
          level.reserved,
          level.overdrawn,
          level.opened ? 1 : 0,
          level.countedAt,
          level.version,
          nowMs,
        ],
      );
    }
    await batch.commit(noResult: true);
    return levels.length;
  }

  Future<int> applyPulled(
    List<StockLevelDto> levels, {
    required String schoolId,
    required int nowMs,
  }) => _db.transaction(
    (txn) => applyLevelsIn(txn, levels, schoolId: schoolId, nowMs: nowMs),
  );

  /// L'écart entre l'horloge du serveur et celle de l'appareil. Les comptages
  /// descendent à l'heure du serveur : sans lui, une tablette mal réglée
  /// croirait déjà comptée une vente faite après.
  Future<void> saveClockSkew({required int serverMs, required int nowMs}) {
    final skew = serverMs - nowMs;
    return SyncMetaDao(_db).setCursor(
      _clockSkew,
      cursor: '${skew.abs() < _skewTolerance ? 0 : skew}',
      syncedAt: nowMs,
    );
  }

  static const _clockSkew = 'boutique_clock_skew';

  /// En deçà, c'est le temps de la réponse, pas une horloge fausse.
  static const _skewTolerance = 60000;

  /// Le stock tel que ce poste doit le montrer maintenant.
  Future<Map<StockKey, StockLevel>> levels(String schoolId) => _db.transaction((
    txn,
  ) async {
    final rows = await txn.query(
      'boutique_stock_levels',
      where: 'school_id = ?',
      whereArgs: [schoolId],
    );
    final server = {
      for (final row in rows)
        (row['product_id'] as String, _size(row['size'])): StockLevel(
          productId: row['product_id'] as String,
          size: _size(row['size']),
          onHand: (row['on_hand'] as num).toInt(),
          reserved: (row['reserved'] as num).toInt(),
          overdrawn: (row['overdrawn'] as num).toInt(),
          opened: row['opened'] == 1,
          countedAt: row['counted_at'] as String?,
        ),
    };
    final skew =
        int.tryParse(await SyncMetaDao(txn).getCursor(_clockSkew) ?? '') ?? 0;
    return replayPendingStock(server, [
      ...await _pendingGestures(txn, schoolId, skew),
      ...await _pendingSales(txn, schoolId, skew),
      ...await _pendingDeliveries(txn, schoolId, skew),
    ]);
  });

  /// Une vente refusée garde son effet : l'article est bien sorti.
  static Future<List<PendingStockFact>> _pendingSales(
    DatabaseExecutor on,
    String schoolId,
    int skew,
  ) async {
    final rows = await on.rawQuery(
      'SELECT COALESCE(a.product_id, a.id) AS product_id, $_shelfSize AS size, '
      'l.quantity AS quantity, '
      'COALESCE(l.delivered_quantity, l.quantity) - COALESCE((SELECT '
      'SUM(d.quantity) FROM boutique_sale_deliveries d WHERE d.line_id = l.id '
      "AND d.sync_status = 'PENDING_SYNC'), 0) AS delivered, "
      's.sold_at AS at FROM boutique_sales s '
      'JOIN boutique_sale_lines l ON l.sale_id = s.id '
      'JOIN ref_boutique_articles a ON a.id = l.article_id '
      'WHERE s.school_id = ? AND a.stock_tracked = 1 '
      "AND s.sync_status <> 'SYNCED'",
      [schoolId],
    );
    return [
      for (final row in rows)
        PendingSale(
          (row['product_id'] as String, _size(row['size'])),
          _ms(row['at']) + skew,
          quantity: (row['quantity'] as num).toInt(),
          delivered: (row['delivered'] as num).toInt(),
        ),
    ];
  }

  static Future<List<PendingStockFact>> _pendingDeliveries(
    DatabaseExecutor on,
    String schoolId,
    int skew,
  ) async {
    final rows = await on.rawQuery(
      'SELECT COALESCE(a.product_id, a.id) AS product_id, $_shelfSize AS size, '
      'd.quantity AS quantity, d.delivered_at AS at '
      'FROM boutique_sale_deliveries d '
      'JOIN boutique_sale_lines l ON l.id = d.line_id '
      'JOIN ref_boutique_articles a ON a.id = l.article_id '
      'WHERE d.school_id = ? AND a.stock_tracked = 1 '
      "AND d.sync_status = 'PENDING_SYNC'",
      [schoolId],
    );
    return [
      for (final row in rows)
        PendingDelivery(
          (row['product_id'] as String, _size(row['size'])),
          _ms(row['at']) + skew,
          (row['quantity'] as num).toInt(),
        ),
    ];
  }

  static Future<List<PendingStockFact>> _pendingGestures(
    DatabaseExecutor on,
    String schoolId,
    int skew,
  ) async {
    final rows = await on.query(
      'boutique_stock_gestures',
      where: "school_id = ? AND sync_status = 'PENDING_SYNC'",
      whereArgs: [schoolId],
      orderBy: 'created_at ASC, rowid ASC',
    );
    return [
      for (final row in rows)
        for (final size in _sizesOf(row['sizes_json']))
          if (row['kind'] == StockGestureKind.reception.wire)
            PendingReception(
              (row['product_id'] as String, size.size),
              _ms(row['recorded_at']) + skew,
              size.quantity,
            )
          else
            PendingCount(
              (row['product_id'] as String, size.size),
              _ms(row['recorded_at']) + skew,
              size.quantity,
            ),
    ];
  }

  /// Le geste et son entrée de file, ensemble.
  Future<void> recordGesture({
    required String id,
    required String outboxEntryId,
    required StockGestureDraft draft,
    required String schoolId,
    required String authorId,
    required String? authorName,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final recordedAt = boutiqueWireInstant(nowMs);
    final sizes = [for (final size in draft.sizes) size.toJson(draft.kind)];
    await txn.insert('boutique_stock_gestures', {
      'id': id,
      'school_id': schoolId,
      'product_id': draft.productId,
      'article_id': draft.articleId,
      'article_label': draft.articleLabel,
      'kind': draft.kind.wire,
      'supplier': draft.supplier,
      'reason_code': draft.reason?.wire,
      'recorded_at': recordedAt,
      'author_name': authorName,
      'sizes_json': jsonEncode(sizes),
      'created_at': nowMs,
    });
    await OutboxDao(txn).enqueue(
      OutboxEntry(
        id: outboxEntryId,
        aggregateType: gestureAggregate,
        aggregateId: draft.productId,
        operation: OutboxOperation.create,
        payload: jsonEncode({
          'authorId': authorId,
          'needsAdjust': draft.needsAdjustRight,
          'gesture': {
            'kind': draft.kind.wire,
            'id': id,
            'articleId': draft.articleId,
            'recordedAt': recordedAt,
            if (draft.kind == StockGestureKind.reception)
              'supplier': draft.supplier,
            if (draft.kind == StockGestureKind.inventory)
              'reasonCode': draft.reason?.wire,
            'sizes': sizes,
          },
        }),
        schoolId: schoolId,
        createdAt: nowMs,
      ),
    );
  });

  /// Le geste est pris en compte : il quitte le calcul local au moment même où
  /// le niveau du serveur, qui le contient, entre en base.
  Future<void> applyGestureAck(
    BoutiqueLotResult result, {
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    await applyLevelsIn(
      txn,
      result.stockLevels,
      schoolId: schoolId,
      nowMs: nowMs,
    );
    await _settle(txn, result.id, 'SYNCED', null);
  });

  Future<void> markGestureFailed(String id, String reason) =>
      _settle(_db, id, 'SYNC_ERROR', reason);

  static Future<void> _settle(
    DatabaseExecutor on,
    String id,
    String status,
    String? error,
  ) => on.update(
    'boutique_stock_gestures',
    {'sync_status': status, 'sync_error': error},
    where: 'id = ?',
    whereArgs: [id],
  );

  /// Une vente v1 a pu garder une taille libre : sans barème, le serveur la
  /// range sans taille.
  static const _shelfSize =
      "CASE WHEN a.size_scheme = 'NONE' THEN NULL ELSE l.size END";

  static String? _size(Object? raw) =>
      raw is String && raw.isNotEmpty ? raw : null;

  static int _ms(Object? iso) =>
      DateTime.tryParse(iso as String? ?? '')?.millisecondsSinceEpoch ?? 0;

  static List<StockGestureSize> _sizesOf(Object? json) {
    try {
      final raw = jsonDecode(json as String? ?? '[]');
      return raw is List
          ? [for (final item in raw) ?StockGestureSize.tryParse(item)]
          : const [];
    } on FormatException {
      return const [];
    }
  }
}
