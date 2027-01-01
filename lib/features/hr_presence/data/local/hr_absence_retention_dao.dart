import 'package:school_app_flutter/core/database/schema/staff_attendance_schema.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les absences « à retenir » choisies sur ce poste (`hr_absence_retentions`),
/// par `agent|jour` — un repère de l'écran, jamais envoyé.
class HrAbsenceRetentionDao {
  final Database _db;

  const HrAbsenceRetentionDao(this._db);

  static final String _table = hrAbsenceRetentionsTable.name;

  static String keyOf(String staffMemberId, String day) =>
      '$staffMemberId|$day';

  /// Les choix du mois `YYYY-MM`.
  Future<Set<String>> ofMonth(String schoolId, String month) async {
    final rows = await _db.query(
      _table,
      columns: ['staff_member_id', 'work_date'],
      where: 'school_id = ? AND work_date LIKE ?',
      whereArgs: [schoolId, '$month-%'],
    );
    return {
      for (final row in rows)
        keyOf(row['staff_member_id']! as String, row['work_date']! as String),
    };
  }

  Future<void> retain(
    String schoolId,
    Iterable<({String staffMemberId, String day})> absences, {
    required int nowMs,
  }) async {
    final batch = _db.batch();
    for (final absence in absences) {
      batch.insert(_table, {
        'school_id': schoolId,
        'staff_member_id': absence.staffMemberId,
        'work_date': absence.day,
        'retained_at': nowMs,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  /// Justifier après coup efface le choix : l'absence n'est plus retenue, et
  /// la dé-justifier la rendrait « à trancher ».
  Future<void> forget(String schoolId, String staffMemberId, String day) =>
      _db.delete(
        _table,
        where: 'school_id = ? AND staff_member_id = ? AND work_date = ?',
        whereArgs: [schoolId, staffMemberId, day],
      );
}
