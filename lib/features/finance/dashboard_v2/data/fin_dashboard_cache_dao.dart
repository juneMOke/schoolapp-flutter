import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';

/// Ce que la photo garde : les chiffres, et la dernière page du journal.
enum FinDashCacheKind {
  dashboard('dashboard'),
  journal('journal');

  const FinDashCacheKind(this.column);
  final String column;
}

/// Une photo, la question qui l'a produite et l'heure de sa lecture.
typedef FinDashCachedPayload = ({
  Map<String, dynamic> query,
  Map<String, dynamic> payload,
  DateTime fetchedAt,
});

/// La dernière photo datée du tableau de bord (`finance_dashboard_cache`,
/// palier v204). **Scopée école et année** : une tablette partagée ne montre
/// pas l'établissement voisin, ni l'an dernier pour l'année en cours.
class FinDashboardCacheDao {
  static const String _table = 'finance_dashboard_cache';

  final Database _db;

  const FinDashboardCacheDao(this._db);

  Future<void> write({
    required String schoolId,
    required String academicYearId,
    required FinDashCacheKind kind,
    required Map<String, dynamic> query,
    required Map<String, dynamic> payload,
    required DateTime fetchedAt,
  }) => _db.insert(_table, {
    'school_id': schoolId,
    'academic_year_id': academicYearId,
    'kind': kind.column,
    'payload': jsonEncode({'query': query, 'response': payload}),
    'fetched_at': fetchedAt.millisecondsSinceEpoch,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  /// `null` sans photo, ou avec une photo illisible, qui ne vaut pas mieux.
  Future<FinDashCachedPayload?> read({
    required String schoolId,
    required String academicYearId,
    required FinDashCacheKind kind,
  }) async {
    final rows = await _db.query(
      _table,
      columns: const ['payload', 'fetched_at'],
      where: 'school_id = ? AND academic_year_id = ? AND kind = ?',
      whereArgs: [schoolId, academicYearId, kind.column],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first['payload'] as String);
    if (decoded is! Map<String, dynamic>) return null;
    final query = decoded['query'];
    final response = decoded['response'];
    if (query is! Map<String, dynamic> || response is! Map<String, dynamic>) {
      return null;
    }
    return (
      query: query,
      payload: response,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(
        rows.first['fetched_at'] as int,
      ),
    );
  }
}
