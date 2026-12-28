import 'dart:convert';

import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les effets d'un mouvement sur les tables que tous les modules lisent.
///
/// Trois règles tiennent la composition :
/// - un changement de classe en attente est une ligne `classroom_transfers`
///   non accusée : le miroir ne bouge pas, chaque lecture compose ;
/// - un premier placement en attente est une ligne membre **provisoire**
///   (`movement_id` non nul), remplacée par la vraie à l'accusé ;
/// - l'annulation d'un placement retire la ligne membre et la garde dans sa
///   ligne de mouvement : le tirage ne la remet pas tant que l'annulation
///   attend.
abstract final class ClassroomMovementSql {
  static const movements = 'classroom_movements';
  static const lines = 'classroom_movement_lines';
  static const members = 'ref_classroom_members';
  static const transfers = 'classroom_transfers';

  static final pending = SyncState.pendingSync.dbValue;
  static final synced = SyncState.synced.dbValue;
  static final failed = SyncState.syncError.dbValue;

  static Future<bool> hasPending(DatabaseExecutor db) async => (await db.query(
    movements,
    columns: ['1'],
    where: 'sync_status = ?',
    whereArgs: [pending],
    limit: 1,
  )).isNotEmpty;

  /// Parmi [studentIds], ceux qu'un mouvement en attente concerne : le serveur
  /// ne leur connaît pas encore la classe que l'écran montre.
  static Future<Set<String>> studentsAwaiting(
    DatabaseExecutor db,
    String yearId,
    List<String> studentIds,
  ) async {
    final marks = List.filled(studentIds.length, '?').join(', ');
    final rows = await db.rawQuery(
      'SELECT DISTINCT l.student_id AS student_id FROM $lines l '
      'JOIN $movements m ON m.id = l.movement_id '
      'WHERE m.sync_status = ? AND m.academic_year_id = ? '
      'AND l.student_id IN ($marks)',
      [pending, yearId, ...studentIds],
    );
    return {for (final r in rows) r['student_id']! as String};
  }

  /// L'annulation en attente qui retient [studentId] hors de toute classe.
  static Future<String?> _pendingRemoval(
    DatabaseExecutor db,
    String studentId,
    String yearId,
  ) async {
    final rows = await db.rawQuery(
      'SELECT l.movement_id FROM $lines l '
      'JOIN $movements m ON m.id = l.movement_id '
      'WHERE l.student_id = ? AND m.academic_year_id = ? '
      'AND m.sync_status = ? AND l.to_classroom_id IS NULL '
      'ORDER BY m.moved_at DESC LIMIT 1',
      [studentId, yearId, pending],
    );
    return rows.isEmpty ? null : rows.single['movement_id'] as String;
  }

  /// Pose l'appartenance que le serveur vient de dire. Elle remplace la ligne
  /// provisoire ; une annulation en attente la garde de côté.
  static Future<void> putMember(
    DatabaseExecutor db,
    Map<String, Object?> member,
  ) async {
    final studentId = member['student_id']! as String;
    final yearId = member['academic_year_id']! as String;
    final removal = await _pendingRemoval(db, studentId, yearId);
    if (removal != null) {
      await db.update(
        lines,
        {'snapshot': jsonEncode(member)},
        where: 'movement_id = ? AND student_id = ?',
        whereArgs: [removal, studentId],
      );
      await db.delete(members, where: 'id = ?', whereArgs: [member['id']]);
      return;
    }
    await db.delete(
      members,
      where:
          'student_id = ? AND academic_year_id = ? AND movement_id IS NOT NULL',
      whereArgs: [studentId, yearId],
    );
    await db.insert(
      members,
      member,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Défait les effets locaux de [movementId], pour tous ses élèves ou pour
  /// [studentId] seul : chacun retrouve la classe que le serveur lui connaît.
  static Future<void> undoLocalEffects(
    DatabaseExecutor db,
    String movementId, {
    String? studentId,
  }) async {
    final only = studentId == null ? '' : ' AND student_id = ?';
    final args = [movementId, ?studentId];
    await db.delete(
      transfers,
      where: "movement_id = ? AND sync_status <> '$synced'$only",
      whereArgs: args,
    );
    await db.delete(members, where: 'movement_id = ?$only', whereArgs: args);
    final kept = await db.query(
      lines,
      columns: ['student_id', 'snapshot'],
      where: 'movement_id = ? AND snapshot IS NOT NULL$only',
      whereArgs: args,
    );
    for (final row in kept) {
      final member = (jsonDecode(row['snapshot']! as String) as Map)
          .cast<String, Object?>();
      // Le lien de l'élève a pu être réécrit depuis (rattachement).
      member['student_id'] = row['student_id'];
      final placedAgain = await db.query(
        members,
        columns: ['id'],
        where: 'student_id = ? AND academic_year_id = ?',
        whereArgs: [member['student_id'], member['academic_year_id']],
        limit: 1,
      );
      if (placedAgain.isEmpty) await db.insert(members, member);
    }
    await db.update(
      lines,
      {'snapshot': null},
      where: 'movement_id = ?$only',
      whereArgs: args,
    );
  }
}
