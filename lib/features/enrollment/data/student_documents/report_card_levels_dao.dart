import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les classes dont on demande le bulletin (pièces jointes v2) : les niveaux
/// du même cycle que le niveau visé, strictement en dessous (ordre du
/// référentiel). Inscrit en 4ème : 1ère, 2ème, 3ème.
class ReportCardLevelsDao {
  final Database _db;

  const ReportCardLevelsDao(this._db);

  /// `levelKey` : code catalogue du niveau, sinon son code dans l'école —
  /// la même règle que le serveur, sans retouche.
  static String keyOf(Map<String, Object?> row) {
    final catalog = row['catalog_level_code'] as String?;
    // Un code catalogue fait d'espaces vaut absent ; sinon gardé tel quel.
    return catalog != null && catalog.trim().isNotEmpty
        ? catalog
        : row['code'] as String? ?? '';
  }

  Future<List<ReportCardLevel>> below(String? targetLevelId) async {
    if (targetLevelId == null || targetLevelId.isEmpty) return const [];
    final rows = await _db.rawQuery(
      'SELECT l.id, l.name, l.code, l.catalog_level_code '
      'FROM ref_school_levels l '
      'JOIN ref_school_levels t ON t.id = ? '
      'WHERE l.level_group_id = t.level_group_id '
      'AND l.display_order < t.display_order '
      'ORDER BY l.display_order, l.name',
      [targetLevelId],
    );
    return [
      for (final row in rows)
        ReportCardLevel(
          schoolLevelId: row['id']! as String,
          levelKey: keyOf(row),
          levelName: row['name'] as String? ?? '',
        ),
    ];
  }
}
