import 'package:school_app_flutter/core/database/projections/enrollment_suspension_sql.dart';
import 'package:school_app_flutter/core/offline/db_batching.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_gesture.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_dto.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_ids.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_sql.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Ce que l'envoi et la descente écrivent : départ, accusé, refus, historique.
class ClassroomMovementSyncDao {
  final Database _db;

  const ClassroomMovementSyncDao(this._db);

  static const _movements = ClassroomMovementSql.movements;
  static const _lines = ClassroomMovementSql.lines;
  static const _members = ClassroomMovementSql.members;
  static const _transfers = ClassroomMovementSql.transfers;

  /// Marque le geste parti. Faux s'il a été effacé entre-temps : il ne doit
  /// plus partir.
  Future<bool> markSent(String movementId, int nowMs) async =>
      await _db.rawUpdate(
        'UPDATE $_movements SET sent_at = COALESCE(sent_at, ?) '
        'WHERE id = ? AND sync_status = ?',
        [nowMs, movementId, ClassroomMovementSql.pending],
      ) >
      0;

  Future<bool> wasSent(String movementId) async => (await _db.query(
    _movements,
    columns: ['1'],
    where: 'id = ? AND sent_at IS NOT NULL',
    whereArgs: [movementId],
  )).isNotEmpty;

  /// Retire du lot un élève dont l'inscription a été refusée (contrat F3). Le
  /// geste n'est jamais parti : son contenu peut encore changer.
  Future<void> dropLine(String movementId, String studentId) =>
      _db.transaction((txn) async {
        await ClassroomMovementSql.undoLocalEffects(
          txn,
          movementId,
          studentId: studentId,
        );
        await txn.update(
          _lines,
          {'outcome': MovementLine.enrollmentRefused},
          where: 'movement_id = ? AND student_id = ?',
          whereArgs: [movementId, studentId],
        );
      });

  /// Sort un élève du lot vers un mouvement à lui, avec ses effets locaux : son
  /// inscription est un doublon que l'agent doit rattacher, les autres
  /// n'attendent pas.
  Future<void> splitLine({
    required String movementId,
    required String studentId,
    required String toMovementId,
    required OutboxEntry entry,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final source = await txn.query(
      _movements,
      where: 'id = ? AND sent_at IS NULL',
      whereArgs: [movementId],
      limit: 1,
    );
    if (source.isEmpty) return;
    await txn.insert(_movements, {...source.single, 'id': toMovementId});
    final keys = [movementId, studentId];
    const where = 'movement_id = ? AND student_id = ?';
    await txn.update(
      _lines,
      {'movement_id': toMovementId},
      where: where,
      whereArgs: keys,
    );
    await txn.update(
      _transfers,
      {
        'id': ClassroomMovementIds.transferOf(toMovementId, studentId),
        'movement_id': toMovementId,
      },
      where: where,
      whereArgs: keys,
    );
    await txn.update(
      _members,
      {
        'id': ClassroomMovementIds.provisionalMember(toMovementId, studentId),
        'movement_id': toMovementId,
      },
      where: where,
      whereArgs: keys,
    );
    await enqueueOutboxGesture(
      txn,
      entryId: ClassroomMovementIds.outboxEntry(toMovementId),
      type: entry.aggregateType,
      aggregateId: entry.aggregateId,
      payload: {'movementId': toMovementId},
      schoolId: entry.schoolId,
      nowMs: nowMs,
      authorId: outboxAuthorOf(entry),
    );
  });

  /// Un autre poste a retiré l'élève de sa classe : la copie qu'une annulation
  /// en attente gardait ne doit plus revenir.
  Future<void> forgetRemovedMember(String memberId) => _db.rawUpdate(
    'UPDATE $_lines SET snapshot = NULL WHERE snapshot LIKE ?',
    ['%"id":"$memberId"%'],
  );

  /// Le serveur refuse le lot, ou le geste n'a plus d'objet : chaque élève
  /// retrouve la classe que le serveur lui connaît.
  ///
  /// Sans [restore], l'élève retiré par une annulation reste sans classe : la
  /// copie gardée n'est plus la vérité.
  Future<void> refuse(String movementId, String code, {bool restore = true}) =>
      _db.transaction((txn) async {
        if (!restore) {
          await txn.update(
            _lines,
            {'snapshot': null},
            where: 'movement_id = ?',
            whereArgs: [movementId],
          );
        }
        await ClassroomMovementSql.undoLocalEffects(txn, movementId);
        await txn.update(
          _movements,
          {'sync_status': ClassroomMovementSql.failed, 'sync_error': code},
          where: 'id = ?',
          whereArgs: [movementId],
        );
      });

  /// Applique la réponse en une transaction : chaque élève reprend la classe
  /// rendue, qu'elle soit celle du geste ou une autre.
  Future<void> applyAck(
    ClassroomMovement movement,
    MovementAck ack, {
    required int nowMs,
  }) => _db.transaction((txn) async {
    await txn.update(
      _movements,
      {
        'sync_status': ClassroomMovementSql.synced,
        'sync_error': null,
        'server_updated_at': ack.serverUpdatedAt,
        'synced_at': nowMs,
      },
      where: 'id = ?',
      whereArgs: [movement.id],
    );
    for (final line in ack.lines) {
      await _settle(txn, movement, ack, line, nowMs);
    }
    for (final c in ack.classrooms) {
      await txn.update(
        'ref_classrooms',
        {
          'total_count': c.totalCount,
          'female_count': c.femaleCount,
          'male_count': c.maleCount,
          'capacity': ?c.capacity,
          'synced_at': nowMs,
        },
        where: 'id = ?',
        whereArgs: [c.id],
      );
    }
    // Une ligne que la réponse ne cite pas ne reste pas en attente.
    await ClassroomMovementSql.undoLocalEffects(txn, movement.id);
    await EnrollmentSuspensionSql.reapplyAfterMemberPull(
      txn,
      ack.lines.map((l) => l.studentId),
    );
  });

  Future<void> _settle(
    Transaction txn,
    ClassroomMovement movement,
    MovementAck ack,
    MovementLineAck line,
    int nowMs,
  ) async {
    final keys = [movement.id, line.studentId];
    final asked = _line(movement, line)?.to;
    // La réponse fait foi : la copie gardée par une annulation ne sert plus.
    await txn.insert(_lines, {
      'movement_id': movement.id,
      'student_id': line.studentId,
      'from_classroom_id': line.from ?? _line(movement, line)?.from,
      'to_classroom_id': line.to ?? _line(movement, line)?.to,
      'outcome': asked != null && line.membership?.classroomId == asked
          ? MovementLine.applied
          : line.reason ?? MovementLine.applied,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    // Un geste plus ancien, resté en file ou refusé, ne masque plus la réponse.
    await txn.delete(
      _transfers,
      where:
          '(movement_id = ? AND student_id = ?) OR (student_id = ? '
          'AND academic_year_id = ? AND sync_status <> ? '
          'AND transferred_at <= ?)',
      whereArgs: [
        ...keys,
        line.studentId,
        movement.academicYearId,
        ClassroomMovementSql.synced,
        movement.movedAt.millisecondsSinceEpoch,
      ],
    );
    final from = line.from, to = line.to;
    if (line.isApplied && from != null && to != null) {
      await txn.insert(_transfers, {
        'id':
            line.transferId ??
            ClassroomMovementIds.transferOf(movement.id, line.studentId),
        'student_id': line.studentId,
        'from_classroom_id': from,
        'to_classroom_id': to,
        'school_level_id': movement.schoolLevelId,
        'academic_year_id': movement.academicYearId,
        'transferred_at': movement.movedAt.millisecondsSinceEpoch,
        'transferred_by': movement.authorId,
        'movement_id': movement.id,
        'sync_status': ClassroomMovementSql.synced,
        'server_updated_at': ack.serverUpdatedAt,
        'synced_at': nowMs,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await txn.delete(
      _members,
      where: 'movement_id = ? AND student_id = ?',
      whereArgs: keys,
    );
    // Une seule classe par élève et par année : l'ancienne ligne s'efface.
    await txn.delete(
      _members,
      where:
          'student_id = ? AND academic_year_id = ? AND movement_id IS NULL '
          'AND id <> ?',
      whereArgs: [
        line.studentId,
        movement.academicYearId,
        line.membership?.id ?? '',
      ],
    );
    final membership = line.membership;
    if (membership != null) {
      await ClassroomMovementSql.putMember(
        txn,
        membership.toMap(syncedAt: nowMs),
      );
    }
  }

  static MovementLine? _line(ClassroomMovement m, MovementLineAck ack) {
    for (final line in m.lines) {
      if (line.studentId == ack.studentId) return line;
    }
    return null;
  }

  /// L'historique tiré. Un geste de ce poste qui attend encore garde ses
  /// lignes : son rejeu l'accusera.
  Future<int> applyPulled(List<MovementDeltaDto> deltas, int nowMs) async {
    await applyInBatches(
      _db,
      deltas,
      apply: (txn, chunk) async {
        for (final delta in chunk) {
          await _applyDelta(txn, delta, nowMs);
        }
      },
    );
    return deltas.length;
  }

  Future<void> _applyDelta(
    Transaction txn,
    MovementDeltaDto delta,
    int nowMs,
  ) async {
    final m = delta.movement;
    final mine = await txn.query(
      _movements,
      columns: ['1'],
      where: 'id = ? AND sync_status = ?',
      whereArgs: [m.id, ClassroomMovementSql.pending],
    );
    if (mine.isNotEmpty) return;
    await txn.insert(_movements, {
      'id': m.id,
      'academic_year_id': m.academicYearId,
      'school_level_id': m.schoolLevelId,
      'kind': m.kind.wire,
      'reverts_id': m.revertsId,
      'moved_at': m.movedAt.millisecondsSinceEpoch,
      'author_id': m.authorId,
      'author_name': m.authorName,
      'author_role': m.authorRole,
      'sync_status': ClassroomMovementSql.synced,
      'server_updated_at': delta.serverUpdatedAt,
      'synced_at': nowMs,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await txn.delete(_lines, where: 'movement_id = ?', whereArgs: [m.id]);
    final batch = txn.batch();
    for (final line in m.lines) {
      batch.insert(_lines, {
        'movement_id': m.id,
        'student_id': line.studentId,
        'from_classroom_id': line.from,
        'to_classroom_id': line.to,
        'outcome': line.outcome ?? MovementLine.applied,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }
}
