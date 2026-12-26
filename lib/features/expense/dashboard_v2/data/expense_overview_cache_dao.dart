import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';

/// `expense_overview_cache` : la dernière réponse du serveur à chaque
/// question (période et bornes), scopée à l'école. Une photo, jamais un
/// miroir : rien ne la recalcule.
class ExpenseOverviewCacheDao {
  static const String _table = 'expense_overview_cache';

  /// Assez pour les périodes courantes ; au-delà, les plus vieilles partent.
  static const int _kept = 24;

  final Database _db;

  const ExpenseOverviewCacheDao(this._db);

  Future<void> write({
    required String schoolId,
    required String questionKey,
    required Map<String, dynamic> payload,
    required DateTime fetchedAt,
  }) => _db.transaction((txn) async {
    await txn.insert(_table, {
      'school_id': schoolId,
      'question_key': questionKey,
      'payload': jsonEncode(payload),
      'fetched_at': fetchedAt.millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await txn.delete(
      _table,
      where:
          'school_id = ? AND question_key NOT IN ('
          'SELECT question_key FROM $_table WHERE school_id = ? '
          'ORDER BY fetched_at DESC LIMIT $_kept)',
      whereArgs: [schoolId, schoolId],
    );
  });

  /// `null` sans photo, ou avec une photo illisible.
  Future<Map<String, dynamic>?> read({
    required String schoolId,
    required String questionKey,
  }) async {
    final rows = await _db.query(
      _table,
      columns: const ['payload'],
      where: 'school_id = ? AND question_key = ?',
      whereArgs: [schoolId, questionKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first['payload'] as String);
    return decoded is Map<String, dynamic> ? decoded : null;
  }
}
