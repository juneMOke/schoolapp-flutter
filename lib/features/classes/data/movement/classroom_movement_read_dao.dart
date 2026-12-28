import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_sql.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Lit les mouvements : un seul pour l'envoi, ceux d'un niveau pour
/// l'historique.
class ClassroomMovementReadDao {
  final DatabaseExecutor _db;

  const ClassroomMovementReadDao(this._db);

  static const _movements = ClassroomMovementSql.movements;
  static const _lines = ClassroomMovementSql.lines;

  Future<ClassroomMovement?> byId(String id) async {
    final rows = await _load('m.id = ?', [id]);
    return rows.isEmpty ? null : rows.single;
  }

  /// Du plus récent au plus ancien.
  Future<List<ClassroomMovement>> ofLevel({
    required String academicYearId,
    required String schoolLevelId,
  }) => _load('m.academic_year_id = ? AND m.school_level_id = ?', [
    academicYearId,
    schoolLevelId,
  ]);

  /// Les élèves de [movement] qu'un mouvement plus récent a déplacés : son
  /// annulation les laisse où ils sont, comme le serveur (`MOVED_SINCE`).
  Future<Set<String>> movedSince(ClassroomMovement movement) async {
    final rows = await _db.rawQuery(
      'SELECT DISTINCT other.student_id AS student_id FROM $_lines mine '
      'JOIN $_lines other ON other.student_id = mine.student_id '
      'AND other.movement_id <> mine.movement_id '
      'JOIN $_movements m ON m.id = other.movement_id '
      'WHERE mine.movement_id = ? AND m.academic_year_id = ? '
      'AND m.sync_status <> ? AND m.moved_at > ? '
      'AND (other.outcome IS NULL OR other.outcome = ?)',
      [
        movement.id,
        movement.academicYearId,
        ClassroomMovementSql.failed,
        movement.movedAt.millisecondsSinceEpoch,
        MovementLine.applied,
      ],
    );
    return {for (final r in rows) r['student_id']! as String};
  }

  Future<List<ClassroomMovement>> _load(
    String where,
    List<Object?> args,
  ) async {
    final rows = await _db.rawQuery(
      'SELECT m.*, EXISTS (SELECT 1 FROM $_movements u '
      'WHERE u.reverts_id = m.id AND u.sync_status <> ?) AS reverted '
      'FROM $_movements m WHERE $where ORDER BY m.moved_at DESC, m.id DESC',
      [ClassroomMovementSql.failed, ...args],
    );
    if (rows.isEmpty) return const [];
    final lines = await _db.rawQuery(
      'SELECT l.* FROM $_lines l JOIN $_movements m ON m.id = l.movement_id '
      'WHERE $where ORDER BY l.rowid',
      args,
    );
    final byMovement = <String, List<MovementLine>>{};
    for (final l in lines) {
      (byMovement[l['movement_id']! as String] ??= []).add(
        MovementLine(
          studentId: l['student_id']! as String,
          from: l['from_classroom_id'] as String?,
          to: l['to_classroom_id'] as String?,
          outcome: l['outcome'] as String?,
        ),
      );
    }
    return [
      for (final r in rows)
        if (MovementKind.fromWire(r['kind'] as String?) case final kind?)
          ClassroomMovement(
            id: r['id']! as String,
            academicYearId: r['academic_year_id']! as String,
            schoolLevelId: r['school_level_id']! as String,
            kind: kind,
            revertsId: r['reverts_id'] as String?,
            movedAt: DateTime.fromMillisecondsSinceEpoch(r['moved_at']! as int),
            authorId: r['author_id'] as String?,
            authorName: r['author_name'] as String?,
            authorRole: r['author_role'] as String?,
            lines: byMovement[r['id']] ?? const [],
            syncState: RecordSyncState.fromDb(r['sync_status'] as String?),
            syncError: r['sync_error'] as String?,
            isReverted: r['reverted'] == 1,
          ),
    ];
  }
}
