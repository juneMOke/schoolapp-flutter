import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';

/// Ce qu'un COMPTE a lu hors de toute école, gardé dans la base de l'appareil
/// pour le relire sans réseau (`account_cache`, v216).
///
/// Clé par compte : sur une tablette partagée, personne ne voit les écoles ni
/// les chiffres d'un autre.
class AccountCacheDao {
  static const String _table = 'account_cache';

  final DatabaseExecutor _db;

  const AccountCacheDao(this._db);

  Future<void> write({
    required String userId,
    required String kind,
    required Map<String, dynamic> payload,
    required DateTime savedAt,
  }) => _db.insert(_table, {
    'user_id': userId,
    'kind': kind,
    'payload': jsonEncode(payload),
    'saved_at': savedAt.millisecondsSinceEpoch,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  /// `null` sans copie, ou avec une copie illisible, qui ne vaut pas mieux.
  Future<(Map<String, dynamic>, DateTime)?> read({
    required String userId,
    required String kind,
  }) async {
    final rows = await _db.query(
      _table,
      where: 'user_id = ? AND kind = ?',
      whereArgs: [userId, kind],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    try {
      final decoded = jsonDecode(rows.first['payload'] as String);
      if (decoded is! Map<String, dynamic>) return null;
      return (
        decoded,
        DateTime.fromMillisecondsSinceEpoch(rows.first['saved_at'] as int),
      );
    } on FormatException {
      return null;
    }
  }
}
