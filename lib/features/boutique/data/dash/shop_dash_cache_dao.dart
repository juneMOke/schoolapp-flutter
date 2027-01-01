import 'dart:convert';

import 'package:school_app_flutter/features/boutique/data/dash/shop_dash_wire.dart';
import 'package:sqflite_common/sqlite_api.dart';

typedef ShopDashPhoto = ({String question, Json response});

/// La dernière photo du tableau de bord et celle du journal, par école et par
/// année. Reprend la table de la v1 : `span_days` n'y distingue plus rien, la
/// question entière est dans le contenu.
class ShopDashCacheDao {
  static const _table = 'boutique_dashboard_cache';
  static const dashboardKind = 'v2-dashboard';
  static const journalKind = 'v2-journal';

  final Database _db;

  const ShopDashCacheDao(this._db);

  Future<void> write({
    required String schoolId,
    required String academicYearId,
    required String kind,
    required String question,
    required Json response,
    required DateTime at,
  }) => _db.insert(_table, {
    'school_id': schoolId,
    'academic_year_id': academicYearId,
    'kind': kind,
    'span_days': 0,
    'payload': jsonEncode({'question': question, 'response': response}),
    'fetched_at': at.millisecondsSinceEpoch,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<ShopDashPhoto?> read({
    required String schoolId,
    required String academicYearId,
    required String kind,
  }) async {
    final rows = await _db.query(
      _table,
      columns: const ['payload'],
      where:
          'school_id = ? AND academic_year_id = ? AND kind = ? '
          'AND span_days = 0',
      whereArgs: [schoolId, academicYearId, kind],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first['payload'] as String);
    if (decoded case {
      'question': final String question,
      'response': final Json response,
    }) {
      return (question: question, response: response);
    }
    return null;
  }
}
