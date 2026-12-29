import 'package:school_app_flutter/core/database/projections/enrollment_suspension_sql.dart';
import 'package:school_app_flutter/core/offline/outbox_author.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_sql.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_write_dao.dart';
import 'package:school_app_flutter/features/classes/data/repositories/offline/classroom_offline_repository_impl.dart'
    show kClassroomTransferAggregateType;
import 'package:sqflite_common/sqlite_api.dart';

/// Ce qui attend encore le serveur dans les classes d'un document.
class ClassListsWaiting {
  /// Les élèves dont ce compte peut envoyer le changement.
  final Set<String> students;

  /// Les classes touchées par le changement d'un autre compte, qui seul peut
  /// l'envoyer.
  final Set<String> foreignClassrooms;

  const ClassListsWaiting(this.students, this.foreignClassrooms);

  bool get isEmpty => students.isEmpty && foreignClassrooms.isEmpty;
}

/// Les élèves de certaines classes dont un changement attend encore : un
/// mouvement, qu'ils entrent ou qu'ils sortent, une désactivation, une
/// réactivation ou l'annulation de leur inscription.
///
/// Un changement refusé n'attend plus rien : il ne compte pas.
class ClassListsPendingDao {
  final Database _db;

  const ClassListsPendingDao(this._db);

  static const _outbox = OutboxDao.table;
  static const _movements = ClassroomMovementSql.movements;
  static const _lines = ClassroomMovementSql.lines;
  static const _transfers = ClassroomMovementSql.transfers;
  static final _pending = ClassroomMovementSql.pending;
  static const _movementType = ClassroomMovementWriteDao.aggregateType;
  static const _suspensionType = EnrollmentSuspensionSql.aggregateType;

  /// L'agrégat du dossier d'inscription, qui porte aussi son annulation.
  static const _enrollmentType = 'ENROLLMENT';

  Future<ClassListsWaiting> waitingIn(
    List<String> classroomIds, {
    required String? currentUid,
  }) async {
    final students = <String>{}, foreign = <String>{};
    for (final row in await _rows(classroomIds)) {
      final payload = row['payload'] as String?;
      if (payload != null && isForeignOutboxAuthor(payload, currentUid)) {
        foreign.addAll([
          for (final side in ['from_id', 'to_id'])
            if (classroomIds.contains(row[side])) row[side]! as String,
        ]);
      } else {
        students.add(row['student_id']! as String);
      }
    }
    return ClassListsWaiting(students, foreign);
  }

  Future<List<Map<String, Object?>>> _rows(List<String> ids) async {
    if (ids.isEmpty) return const [];
    const chosen = '(SELECT id FROM chosen)';
    const touched =
        '(from_classroom_id IN $chosen OR to_classroom_id IN $chosen)';
    // La classe d'un élève est son appartenance courante, pas une ancienne.
    String member(String student, String year) =>
        'JOIN ${ClassroomMovementSql.members} cm ON cm.id = '
        '${EnrollmentSuspensionSql.currentMemberId(student, year)} '
        'AND cm.classroom_id IN $chosen ';
    return _db.rawQuery(
      'WITH chosen(id) AS (VALUES ${_values(ids.length)}) '
      'SELECT l.student_id, l.from_classroom_id AS from_id, '
      'l.to_classroom_id AS to_id, o.payload FROM $_lines l '
      'JOIN $_movements m ON m.id = l.movement_id '
      "LEFT JOIN $_outbox o ON o.id = '$_movementType:' || m.id "
      "WHERE m.sync_status = '$_pending' AND $touched "
      'UNION ALL '
      // Un transfert de la version précédente, encore dans la file.
      'SELECT t.student_id, t.from_classroom_id, t.to_classroom_id, o.payload '
      'FROM $_transfers t LEFT JOIN $_outbox o '
      "ON o.aggregate_type = '$kClassroomTransferAggregateType' "
      'AND o.aggregate_id = t.id '
      "WHERE t.sync_status = '$_pending' AND t.movement_id IS NULL "
      'AND $touched '
      'UNION ALL '
      'SELECT es.student_id, NULL, cm.classroom_id, o.payload FROM $_outbox o '
      'JOIN ${EnrollmentSuspensionSql.table} es '
      'ON es.enrollment_id = o.aggregate_id '
      '${member('es.student_id', 'es.academic_year_id')}'
      "WHERE o.aggregate_type = '$_suspensionType' AND o.status = 'PENDING' "
      'UNION ALL '
      'SELECT e.student_id, NULL, cm.classroom_id, o.payload FROM $_outbox o '
      "JOIN enrollments e ON e.id = o.aggregate_id AND e.status = 'CANCELLED' "
      '${member('e.student_id', 'e.academic_year_id')}'
      "WHERE o.aggregate_type = '$_enrollmentType' AND o.status = 'PENDING'",
      ids,
    );
  }

  static String _values(int count) => List.filled(count, '(?)').join(', ');

  /// Fait repartir tout de suite ce qui attendait son délai de reprise pour
  /// [students], et ce dont leur envoi dépend : l'inscription, les gestes plus
  /// anciens sur les mêmes élèves.
  ///
  /// [woken] retient les tentatives déjà faites : une écriture qui vient
  /// d'échouer garde son délai. Le compte d'un collègue n'est pas réveillé.
  Future<void> wake(
    Set<String> students, {
    required String? currentUid,
    required Map<String, int> woken,
  }) async {
    if (students.isEmpty) return;
    final rows = await _db.rawQuery(
      'WITH RECURSIVE held(student_id) AS ('
      'VALUES ${_values(students.length)} '
      'UNION SELECT other.student_id FROM held '
      'JOIN $_lines mine ON mine.student_id = held.student_id '
      'JOIN $_movements m ON m.id = mine.movement_id '
      "AND m.sync_status = '$_pending' "
      'JOIN $_lines other ON other.movement_id = m.id) '
      'SELECT id, payload, attempts FROM $_outbox '
      "WHERE status = 'PENDING' AND next_attempt_at > 0 AND ("
      "(aggregate_type = '$_movementType' AND id IN ("
      "SELECT '$_movementType:' || movement_id FROM $_lines "
      'WHERE student_id IN (SELECT student_id FROM held))) OR '
      "(aggregate_type = '$kClassroomTransferAggregateType' "
      'AND aggregate_id IN (SELECT id FROM $_transfers '
      'WHERE student_id IN (SELECT student_id FROM held))) OR '
      "(aggregate_type IN ('$_suspensionType', '$_enrollmentType') "
      'AND aggregate_id IN (SELECT id FROM enrollments '
      'WHERE student_id IN (SELECT student_id FROM held) '
      'UNION SELECT enrollment_id FROM ${EnrollmentSuspensionSql.table} '
      'WHERE student_id IN (SELECT student_id FROM held))))',
      students.toList(),
    );
    for (final row in rows) {
      final id = row['id']! as String, attempts = row['attempts']! as int;
      if (isForeignOutboxAuthor(row['payload']! as String, currentUid)) {
        continue;
      }
      if (woken.putIfAbsent(id, () => attempts) != attempts) continue;
      await _db.update(
        _outbox,
        {'next_attempt_at': 0},
        where: "id = ? AND status = 'PENDING'",
        whereArgs: [id],
      );
    }
  }
}
