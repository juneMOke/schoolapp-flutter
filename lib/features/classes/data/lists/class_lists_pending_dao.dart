import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_sql.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les élèves de certaines classes dont un mouvement attend encore le
/// serveur, qu'ils y entrent ou qu'ils en sortent.
class ClassListsPendingDao {
  final Database _db;

  const ClassListsPendingDao(this._db);

  /// Un mouvement refusé n'attend plus rien : il ne compte pas.
  Future<int> countIn(List<String> classroomIds) async {
    if (classroomIds.isEmpty) return 0;
    final marks = List.filled(classroomIds.length, '?').join(', ');
    final touched =
        'from_classroom_id IN ($marks) OR to_classroom_id IN ($marks)';
    final pending = ClassroomMovementSql.pending;
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) AS n FROM ('
      'SELECT l.student_id FROM ${ClassroomMovementSql.lines} l '
      'JOIN ${ClassroomMovementSql.movements} m ON m.id = l.movement_id '
      'WHERE m.sync_status = ? AND ($touched) '
      'UNION '
      // Un transfert de la version précédente, encore dans la file.
      'SELECT student_id FROM ${ClassroomMovementSql.transfers} '
      'WHERE sync_status = ? AND movement_id IS NULL AND ($touched))',
      [
        pending,
        ...classroomIds,
        ...classroomIds,
        pending,
        ...classroomIds,
        ...classroomIds,
      ],
    );
    return rows.single['n']! as int;
  }
}
