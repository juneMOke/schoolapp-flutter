import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';

/// Une réponse gardée, son `ETag` et l'heure où le serveur l'a donnée.
typedef ClassResultsCachedPayload = ({
  Map<String, dynamic> payload,
  String? etag,
  DateTime fetchedAt,
});

/// La copie de la page d'une classe, par (année, classe, cible demandée).
///
/// Elle loge dans `results_dashboard_cache` (palier v98), sous une clé
/// préfixée `rcl|` qui ne peut pas rencontrer une question du tableau de
/// bord (`cibleKey|scope|scopeId`). Pas de table neuve, donc pas de palier
/// de base : la même lecture gardée, la même borne (les plus anciennes
/// réponses des deux pages sont oubliées ensemble).
class ClassResultsCacheDao {
  static const String _table = 'results_dashboard_cache';

  final Database _db;

  const ClassResultsCacheDao(this._db);

  /// La cible **demandée** (vide = cible par défaut du serveur) : la même
  /// question rouvre la même copie.
  static String keyOf(String classroomId, String? cibleKey) =>
      ['rcl', classroomId, cibleKey ?? ''].join('|');

  Future<void> write({
    required String academicYearId,
    required String classroomId,
    required String? cibleKey,
    required Map<String, dynamic> payload,
    required String? etag,
    required DateTime fetchedAt,
  }) => _db.insert(_table, {
    'academic_year_id': academicYearId,
    'question_key': keyOf(classroomId, cibleKey),
    'etag': etag,
    'payload': jsonEncode(payload),
    'fetched_at': fetchedAt.millisecondsSinceEpoch,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  /// `null` sans copie — ou avec une copie illisible, qui ne vaut pas mieux.
  Future<ClassResultsCachedPayload?> read({
    required String academicYearId,
    required String classroomId,
    required String? cibleKey,
  }) async {
    final rows = await _db.query(
      _table,
      columns: const ['payload', 'etag', 'fetched_at'],
      where: 'academic_year_id = ? AND question_key = ?',
      whereArgs: [academicYearId, keyOf(classroomId, cibleKey)],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first['payload'] as String);
    if (decoded is! Map<String, dynamic>) return null;
    return (
      payload: decoded,
      etag: rows.first['etag'] as String?,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(
        rows.first['fetched_at'] as int,
      ),
    );
  }

  /// Rafraîchit l'heure d'une copie confirmée par un `304`.
  Future<void> touch({
    required String academicYearId,
    required String classroomId,
    required String? cibleKey,
    required DateTime fetchedAt,
  }) => _db.update(
    _table,
    {'fetched_at': fetchedAt.millisecondsSinceEpoch},
    where: 'academic_year_id = ? AND question_key = ?',
    whereArgs: [academicYearId, keyOf(classroomId, cibleKey)],
  );
}
