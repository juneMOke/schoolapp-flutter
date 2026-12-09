import 'dart:convert';

import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:sqflite_common/sqlite_api.dart';

/// Une liste gardée : la réponse du serveur telle quelle, son `ETag`, l'heure
/// où elle a été reçue (ou confirmée par un `304`).
typedef BulletinsCachedList = ({
  Object? payload,
  String? etag,
  DateTime fetchedAt,
});

/// `bulletins_list_cache` : la dernière liste des bulletins de chaque étape
/// ouverte sur cette tablette. Ne lève jamais : une copie illisible vaut une
/// copie absente.
class BulletinsListCache {
  static const String _table = 'bulletins_list_cache';

  final Database _db;
  final Clock _now;

  const BulletinsListCache(this._db, {Clock now = systemClock}) : _now = now;

  Future<BulletinsCachedList?> read(String classroomId, String cibleId) async {
    try {
      final rows = await _db.query(
        _table,
        where: 'classroom_id = ? AND cible_id = ?',
        whereArgs: [classroomId, cibleId],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      final row = rows.first;
      return (
        payload: jsonDecode(row['payload'] as String),
        etag: row['etag'] as String?,
        fetchedAt: DateTime.fromMillisecondsSinceEpoch(
          row['fetched_at'] as int,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> write({
    required String classroomId,
    required String cibleId,
    required Object? payload,
    required String? etag,
  }) async {
    try {
      final at = _now();
      if (payload == null) {
        await _db.update(
          _table,
          {'fetched_at': at},
          where: 'classroom_id = ? AND cible_id = ?',
          whereArgs: [classroomId, cibleId],
        );
        return;
      }
      await _db.insert(_table, {
        'classroom_id': classroomId,
        'cible_id': cibleId,
        'etag': etag,
        'payload': jsonEncode(payload),
        'fetched_at': at,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (_) {
      // Une copie de moins : la liste reste servie en ligne.
    }
  }
}
