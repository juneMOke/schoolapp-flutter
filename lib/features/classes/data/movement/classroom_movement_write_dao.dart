import 'dart:convert';
import 'dart:math' as math;

import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_gesture.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_ids.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_sql.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Un geste à enregistrer : ce que l'écran a décidé, ce que la session sait.
class MovementDraft {
  final String id;
  final String academicYearId;
  final String schoolLevelId;
  final MovementKind kind;
  final String? revertsId;
  final List<MovementLine> lines;
  final String? authorId;
  final String? authorName;
  final String? authorRole;
  final String? schoolId;
  final int nowMs;

  const MovementDraft({
    required this.id,
    required this.academicYearId,
    required this.schoolLevelId,
    required this.kind,
    required this.lines,
    required this.nowMs,
    this.revertsId,
    this.authorId,
    this.authorName,
    this.authorRole,
    this.schoolId,
  });
}

/// Écrit un geste, ses effets locaux et son entrée de file dans **une**
/// transaction.
class ClassroomMovementWriteDao {
  static const aggregateType = 'CLASSROOM_MOVEMENT';

  final Database _db;

  const ClassroomMovementWriteDao(this._db);

  static const _movements = ClassroomMovementSql.movements;
  static const _lines = ClassroomMovementSql.lines;
  static const _members = ClassroomMovementSql.members;
  static const _transfers = ClassroomMovementSql.transfers;

  /// Rend le nombre d'élèves retenus : un élève à placer qui a déjà une classe
  /// (une descente est passée pendant l'aperçu, un double appui) est laissé où
  /// il est. À zéro, rien n'est écrit.
  Future<int> record(MovementDraft draft) => _db.transaction((txn) async {
    final kept = <MovementLine>[];
    for (final line in draft.lines) {
      final places = line.from == null && line.to != null;
      if (places && await _hasClass(txn, draft, line.studentId)) continue;
      kept.add(line);
    }
    if (kept.isNotEmpty) await _record(txn, draft, kept);
    return kept.length;
  });

  Future<bool> _hasClass(
    Transaction txn,
    MovementDraft d,
    String studentId,
  ) async => (await txn.query(
    _members,
    columns: ['1'],
    where: 'student_id = ? AND academic_year_id = ?',
    whereArgs: [studentId, d.academicYearId],
    limit: 1,
  )).isNotEmpty;

  Future<void> _record(
    Transaction txn,
    MovementDraft d,
    List<MovementLine> lines,
  ) async {
    final movedAt = await _movedAt(txn, d);
    await txn.insert(_movements, {
      'id': d.id,
      'academic_year_id': d.academicYearId,
      'school_level_id': d.schoolLevelId,
      'kind': d.kind.wire,
      'reverts_id': d.revertsId,
      'moved_at': movedAt,
      'author_id': d.authorId,
      'author_name': d.authorName,
      'author_role': d.authorRole,
      'sync_status': ClassroomMovementSql.pending,
    });
    for (final line in lines) {
      await _recordLine(txn, d, line, movedAt);
    }
    await enqueueOutboxGesture(
      txn,
      entryId: ClassroomMovementIds.outboxEntry(d.id),
      type: aggregateType,
      aggregateId: d.schoolLevelId,
      payload: {'movementId': d.id},
      schoolId: d.schoolId,
      nowMs: d.nowMs,
      authorId: d.authorId,
    );
  }

  /// L'heure du geste : jamais avant ce que la tablette sait déjà de ces
  /// élèves, même si son horloge retarde (contrat F1).
  Future<int> _movedAt(Transaction txn, MovementDraft d) async {
    var movedAt = d.nowMs;
    for (final line in d.lines) {
      final rows = await txn.rawQuery(
        'SELECT MAX(at) AS at FROM ('
        'SELECT placed_at AS at FROM $_members '
        'WHERE student_id = ? AND academic_year_id = ? '
        'UNION ALL SELECT m.moved_at FROM $_lines l '
        'JOIN $_movements m ON m.id = l.movement_id '
        'WHERE l.student_id = ? AND m.academic_year_id = ? '
        'AND m.sync_status <> ? '
        'UNION ALL SELECT transferred_at FROM $_transfers '
        'WHERE student_id = ? AND academic_year_id = ?)',
        [
          line.studentId,
          d.academicYearId,
          line.studentId,
          d.academicYearId,
          ClassroomMovementSql.failed,
          line.studentId,
          d.academicYearId,
        ],
      );
      final known = rows.single['at'] as int?;
      if (known != null) movedAt = math.max(movedAt, known + 1);
    }
    return movedAt;
  }

  Future<void> _recordLine(
    Transaction txn,
    MovementDraft d,
    MovementLine line,
    int movedAt,
  ) async {
    String? snapshot;
    final from = line.from, to = line.to;
    if (to == null) {
      snapshot = await _removeMember(txn, d.academicYearId, line.studentId);
    } else if (from == null) {
      await _insertProvisional(txn, d, line.studentId, to, movedAt);
    } else {
      await txn.insert(_transfers, {
        'id': ClassroomMovementIds.transferOf(d.id, line.studentId),
        'student_id': line.studentId,
        'from_classroom_id': from,
        'to_classroom_id': to,
        'school_level_id': d.schoolLevelId,
        'academic_year_id': d.academicYearId,
        'transferred_at': movedAt,
        'transferred_by': d.authorId,
        'movement_id': d.id,
        'sync_status': ClassroomMovementSql.pending,
      });
    }
    await txn.insert(_lines, {
      'movement_id': d.id,
      'student_id': line.studentId,
      'from_classroom_id': from,
      'to_classroom_id': to,
      'snapshot': snapshot,
    });
  }

  /// Retire l'élève de sa classe ; rend la vraie ligne, à remettre si le
  /// serveur refuse. Une ligne provisoire n'a rien à rendre.
  Future<String?> _removeMember(
    Transaction txn,
    String yearId,
    String studentId,
  ) async {
    const where = 'student_id = ? AND academic_year_id = ?';
    final rows = await txn.query(
      _members,
      where: '$where AND movement_id IS NULL',
      whereArgs: [studentId, yearId],
      orderBy: "(status = 'ACTIVE') DESC, updated_at DESC",
      limit: 1,
    );
    await txn.delete(_members, where: where, whereArgs: [studentId, yearId]);
    return rows.isEmpty ? null : jsonEncode(rows.single);
  }

  Future<void> _insertProvisional(
    Transaction txn,
    MovementDraft d,
    String studentId,
    String classroomId,
    int movedAt,
  ) async {
    final rows = await txn.rawQuery(
      'SELECT s.first_name, s.last_name, s.surname, s.gender, '
      '(SELECT e.annual_matriculation_number FROM enrollments e '
      'WHERE e.student_id = s.id AND e.academic_year_id = ? '
      "AND e.status = 'COMPLETED' LIMIT 1) AS matricule "
      'FROM students s WHERE s.id = ?',
      [d.academicYearId, studentId],
    );
    final student = rows.isEmpty ? const <String, Object?>{} : rows.single;
    await txn.insert(_members, {
      'id': ClassroomMovementIds.provisionalMember(d.id, studentId),
      'student_id': studentId,
      'classroom_id': classroomId,
      'academic_year_id': d.academicYearId,
      'student_first_name': student['first_name'] ?? '',
      'student_last_name': student['last_name'] ?? '',
      'student_middle_name': student['surname'],
      'student_gender': student['gender'] ?? 'OTHER',
      'status': 'ACTIVE',
      'placement': d.kind.placementOf?.wire,
      'placed_at': movedAt,
      'annual_matriculation_number': student['matricule'],
      'movement_id': d.id,
      'updated_at': movedAt,
    });
  }

  /// Efface un geste qui n'est jamais parti, et son entrée de file. Faux s'il
  /// est parti, ou si un geste plus récent touche l'un de ses élèves : il faut
  /// alors un mouvement d'annulation.
  Future<bool> discardUnsent(String movementId) => _db.transaction((txn) async {
    final rows = await txn.query(
      _movements,
      where: 'id = ? AND sync_status = ? AND sent_at IS NULL',
      whereArgs: [movementId, ClassroomMovementSql.pending],
      limit: 1,
    );
    if (rows.isEmpty) return false;
    final later = await txn.rawQuery(
      'SELECT 1 FROM $_lines mine '
      'JOIN $_lines other ON other.student_id = mine.student_id '
      'AND other.movement_id <> mine.movement_id '
      'JOIN $_movements m ON m.id = other.movement_id '
      'WHERE mine.movement_id = ? AND m.academic_year_id = ? '
      'AND m.sync_status = ? AND m.moved_at > ? LIMIT 1',
      [
        movementId,
        rows.single['academic_year_id'],
        ClassroomMovementSql.pending,
        rows.single['moved_at'],
      ],
    );
    if (later.isNotEmpty) return false;
    await ClassroomMovementSql.undoLocalEffects(txn, movementId);
    await txn.delete(_lines, where: 'movement_id = ?', whereArgs: [movementId]);
    await txn.delete(_movements, where: 'id = ?', whereArgs: [movementId]);
    // L'agrégat disparaît dans la même transaction : rien ne reste à acquitter.
    await txn.delete(
      OutboxDao.table,
      where: 'id = ?',
      whereArgs: [ClassroomMovementIds.outboxEntry(movementId)],
    );
    return true;
  });
}
