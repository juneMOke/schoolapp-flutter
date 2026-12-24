import 'dart:convert';

import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/local_stock_gesture.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les réceptions et comptages de ce poste que le serveur n'a pas pris.
class LocalStockGestureDao {
  final Database _db;

  const LocalStockGestureDao(this._db);

  /// Un geste refusé puis refait n'est plus à montrer : un geste plus récent
  /// du même genre, accepté, l'a remplacé.
  Future<List<LocalStockGesture>> unsettled(String schoolId) async {
    final rows = await _db.rawQuery(
      'SELECT g.* FROM boutique_stock_gestures g WHERE g.school_id = ? '
      "AND (g.sync_status = 'PENDING_SYNC' OR (g.sync_status = 'SYNC_ERROR' "
      'AND NOT EXISTS (SELECT 1 FROM boutique_stock_gestures n '
      'WHERE n.school_id = g.school_id AND n.product_id = g.product_id '
      "AND n.sync_status = 'SYNCED' AND n.created_at > g.created_at "
      "AND (n.kind = 'RECEPTION') = (g.kind = 'RECEPTION')))) "
      'ORDER BY g.created_at DESC, g.rowid DESC',
      [schoolId],
    );
    return [for (final row in rows) ?_read(row)];
  }

  /// Les fournisseurs saisis sur ce poste, le plus récent d'abord.
  Future<List<String>> suppliers(String schoolId) async {
    final rows = await _db.rawQuery(
      'SELECT supplier FROM boutique_stock_gestures WHERE school_id = ? '
      "AND supplier IS NOT NULL AND supplier <> '' "
      'GROUP BY supplier ORDER BY MAX(created_at) DESC',
      [schoolId],
    );
    return [for (final row in rows) row['supplier'] as String];
  }

  static LocalStockGesture? _read(Map<String, Object?> row) {
    final kind = StockGestureKind.fromWire(row['kind'] as String?);
    final at = DateTime.tryParse(row['recorded_at'] as String? ?? '');
    if (kind == null || at == null) return null;
    return LocalStockGesture(
      id: row['id'] as String,
      kind: kind,
      articleId: row['article_id'] as String,
      articleLabel: row['article_label'] as String? ?? '',
      recordedAt: at,
      authorName: row['author_name'] as String?,
      sizes: _sizes(row['sizes_json']),
      refused: row['sync_status'] == 'SYNC_ERROR',
      refusedBecause: row['sync_error'] as String?,
    );
  }

  static List<StockGestureSize> _sizes(Object? json) {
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
