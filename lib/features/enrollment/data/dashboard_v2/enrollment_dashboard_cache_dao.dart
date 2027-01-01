import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';

/// La photo hors ligne de la vue d'ensemble (`enrollment_dashboard_cache`),
/// et le compte des brouillons du poste.
///
/// **Scopée école et année** : une tablette partagée ne montre pas les
/// chiffres de l'établissement voisin, et une photo de l'an dernier ne passe
/// pas pour celle de l'année en cours.
class EnrollmentDashboardCacheDao {
  static const String _table = 'enrollment_dashboard_cache';

  final Database _db;

  const EnrollmentDashboardCacheDao(this._db);

  Future<void> write({
    required String schoolId,
    required String academicYearId,
    required Map<String, dynamic> payload,
    required DateTime fetchedAt,
  }) => _db.insert(_table, {
    'school_id': schoolId,
    'academic_year_id': academicYearId,
    'payload': jsonEncode(payload),
    'fetched_at': fetchedAt.millisecondsSinceEpoch,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  /// `null` sans photo, ou avec une photo illisible, qui ne vaut pas mieux.
  Future<Map<String, dynamic>?> read({
    required String schoolId,
    required String academicYearId,
  }) async {
    final rows = await _db.query(
      _table,
      columns: const ['payload'],
      where: 'school_id = ? AND academic_year_id = ?',
      whereArgs: [schoolId, academicYearId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first['payload'] as String);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  /// Les dossiers commencés sur cette tablette et pas encore confirmés,
  /// pour l'année (décision 2). Un dossier rouvert pour correction en fait
  /// partie : il attend lui aussi d'être confirmé au guichet.
  Future<int> countDeviceDrafts(String academicYearId) async {
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) AS n FROM enrollments '
      'WHERE academic_year_id = ? AND sync_status = ?',
      [academicYearId, SyncState.draft.dbValue],
    );
    return (rows.first['n'] as int?) ?? 0;
  }
}
