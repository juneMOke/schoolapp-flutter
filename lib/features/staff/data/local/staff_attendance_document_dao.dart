import 'dart:convert';

import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_document_local_model.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_local_model.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_document_dto.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les pièces jointes des justifications : lecture, gestes et accusés.
///
/// L'entrée d'envoi est **déterministe** (`STAFF_ATTENDANCE_DOCUMENT:<id>`) :
/// retirer une pièce encore en file remplace son dépôt par son retrait.
///
/// Les méthodes qui effacent des lignes rendent les `id` dont l'appelant doit
/// effacer les octets.
class StaffAttendanceDocumentDao {
  final Database _db;

  const StaffAttendanceDocumentDao(this._db);

  static const String table = StaffAttendanceDocumentLocalModel.table;
  static const String aggregateType = 'STAFF_ATTENDANCE_DOCUMENT';

  static String entryId(String documentId) => '$aggregateType:$documentId';

  /// La pièce vivante d'un pointage **justifié** : celle de la tablette
  /// d'abord, sinon la dernière du serveur. Sans motif, seule se montre celle
  /// qu'un autre poste a retirée et que l'on peut remettre.
  Future<StaffAttendanceDocumentLocalModel?> current(
    String attendanceId,
  ) async {
    final rows = await _db.rawQuery(
      'SELECT d.* FROM $table d '
      'JOIN ${StaffAttendanceLocalModel.table} r ON r.id = d.attendance_id '
      'WHERE d.attendance_id = ? AND d.removal_pending = 0 '
      'AND (r.justification_reason IS NOT NULL OR d.sync_error_code = ?) '
      'ORDER BY d.sync_status = ?, d.server_updated_at DESC LIMIT 1',
      [
        attendanceId,
        StaffAttendanceDocumentLocalModel.withdrawnCode,
        RecordSyncState.synced.dbValue,
      ],
    );
    return rows.isEmpty ? null : StaffAttendanceDocumentLocalModel(rows.single);
  }

  Future<StaffAttendanceDocumentLocalModel?> find(String id) async {
    final rows = await _db.query(table, where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : StaffAttendanceDocumentLocalModel(rows.single);
  }

  /// Joint [document] et met son dépôt en file. Une pièce que le serveur n'a
  /// jamais accusée cède la place ; celle du serveur reste, cachée par la
  /// neuve, jusqu'à ce que celle-ci soit accusée.
  Future<List<String>> attach(
    StaffAttendanceDocumentDto document, {
    required String authorId,
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final replaced = [
      for (final row in await txn.query(
        table,
        columns: ['id'],
        where: 'attendance_id = ? AND sync_status <> ? AND removal_pending = 0',
        whereArgs: [document.attendanceId, RecordSyncState.synced.dbValue],
      ))
        row['id']! as String,
    ];
    for (final id in replaced) {
      await txn.delete(table, where: 'id = ?', whereArgs: [id]);
      await txn.delete(
        OutboxDao.table,
        where: 'id = ?',
        whereArgs: [entryId(id)],
      );
    }
    await txn.insert(table, {
      ...StaffAttendanceDocumentLocalModel.columns(
        document,
        schoolId: schoolId,
        nowMs: nowMs,
        state: RecordSyncState.pending,
      ),
      'deposited_here': 1,
    });
    await _enqueue(
      txn,
      StaffAttendanceDocumentGestureDto(
        id: document.id,
        attendanceId: document.attendanceId,
        authorId: authorId,
      ),
      staffMemberId: document.staffMemberId,
      schoolId: schoolId,
      nowMs: nowMs,
    );
    return replaced;
  });

  /// Retire toute pièce du pointage : cachée ici, retirée au serveur par sa
  /// propre entrée — y compris une pièce en file, dont le dépôt est peut-être
  /// déjà parti.
  Future<void> remove(
    String attendanceId, {
    required String authorId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final rows = await txn.query(
      table,
      where: 'attendance_id = ? AND removal_pending = 0',
      whereArgs: [attendanceId],
    );
    for (final row in rows) {
      final id = row['id']! as String;
      await txn.update(
        table,
        {'removal_pending': 1, 'updated_at': nowMs},
        where: 'id = ?',
        whereArgs: [id],
      );
      await _enqueue(
        txn,
        StaffAttendanceDocumentGestureDto(
          id: id,
          attendanceId: attendanceId,
          authorId: authorId,
          removal: true,
        ),
        staffMemberId: row['staff_member_id']! as String,
        schoolId: row['school_id']! as String,
        nowMs: nowMs,
      );
    }
  });

  static Future<void> _enqueue(
    DatabaseExecutor txn,
    StaffAttendanceDocumentGestureDto gesture, {
    required String staffMemberId,
    required String schoolId,
    required int nowMs,
  }) => OutboxDao(txn).enqueue(
    OutboxEntry(
      id: entryId(gesture.id),
      aggregateType: aggregateType,
      aggregateId: staffMemberId,
      operation: gesture.removal
          ? OutboxOperation.update
          : OutboxOperation.create,
      payload: jsonEncode(gesture.toJson()),
      schoolId: schoolId,
      createdAt: nowMs,
    ),
  );

  /// Dépôt accusé : la pièce est celle du serveur, et les autres du même
  /// pointage sont remplacées. Une pièce retirée pendant l'envoi reste cachée :
  /// son retrait attend dans la file.
  Future<List<String>> applyAck(
    StaffAttendanceDocumentDto ack, {
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final columns = StaffAttendanceDocumentLocalModel.columns(
      ack,
      schoolId: schoolId,
      nowMs: nowMs,
    )..remove('removal_pending');
    await txn.update(table, columns, where: 'id = ?', whereArgs: [ack.id]);
    const others =
        'attendance_id = ? AND id <> ? AND sync_status = ? '
        'AND removal_pending = 0';
    final args = [ack.attendanceId, ack.id, RecordSyncState.synced.dbValue];
    final replaced = await txn.query(
      table,
      columns: ['id'],
      where: others,
      whereArgs: args,
    );
    await txn.delete(table, where: others, whereArgs: args);
    return [for (final row in replaced) row['id']! as String];
  });

  /// Dépôt refusé : la pièce reste, marquée, pour être remplacée ou retirée.
  Future<void> markRejected(
    String id, {
    required String? code,
    required String reason,
    required int nowMs,
  }) => _db.update(
    table,
    {
      'sync_status': RecordSyncState.failed.dbValue,
      'sync_error': reason,
      'sync_error_code': code,
      'updated_at': nowMs,
    },
    where: 'id = ?',
    whereArgs: [id],
  );

  /// Retrait refusé (mois clos) : la pièce est toujours au serveur, elle
  /// redevient visible.
  Future<void> restore(String id, {required int nowMs}) => _db.update(
    table,
    {'removal_pending': 0, 'updated_at': nowMs},
    where: 'id = ?',
    whereArgs: [id],
  );

  Future<void> delete(String id) =>
      _db.delete(table, where: 'id = ?', whereArgs: [id]);

  /// Applique une page descendue. Une pièce retirée au serveur disparaît ; une
  /// pièce retirée ici et pas encore là-bas ne revient pas.
  Future<List<String>> applyPulled(
    List<StaffAttendanceDocumentDto> deltas, {
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final gone = <String>[];
    for (final delta in deltas) {
      if (delta.removedAt != null) {
        if (await _keepWithdrawn(txn, delta, nowMs)) continue;
        gone.add(delta.id);
        await txn.delete(table, where: 'id = ?', whereArgs: [delta.id]);
        continue;
      }
      final hidden = await txn.query(
        table,
        columns: ['id'],
        where: 'id = ? AND removal_pending = 1',
        whereArgs: [delta.id],
      );
      if (hidden.isNotEmpty) continue;
      final columns = StaffAttendanceDocumentLocalModel.columns(
        delta,
        schoolId: schoolId,
        nowMs: nowMs,
      );
      // Mise à jour d'abord : `deposited_here` est propre au poste.
      final updated = await txn.update(
        table,
        columns,
        where: 'id = ?',
        whereArgs: [delta.id],
      );
      if (updated == 0) await txn.insert(table, columns);
    }
    return gone;
  });

  /// Un autre poste a retiré le motif, et la pièce avec lui : celui qui l'a
  /// jointe garde la sienne. Remplacée, ou retirée seule (le motif est resté),
  /// c'est un geste voulu : rien n'est gardé.
  static Future<bool> _keepWithdrawn(
    DatabaseExecutor txn,
    StaffAttendanceDocumentDto delta,
    int nowMs,
  ) async {
    if (delta.replacedById != null) return false;
    return _markWithdrawn(txn, delta.id, nowMs);
  }

  /// Garde la pièce de ce poste dont le motif est parti sans qu'il l'ait
  /// retiré ; faux si elle n'est pas à garder.
  Future<bool> keepWithdrawn(String id, {required int nowMs}) =>
      _markWithdrawn(_db, id, nowMs);

  static Future<bool> _markWithdrawn(
    DatabaseExecutor db,
    String id,
    int nowMs,
  ) async {
    final kept = await db.rawUpdate(
      'UPDATE $table SET sync_status = ?, sync_error_code = ?, updated_at = ? '
      'WHERE id = ? AND deposited_here = 1 AND removal_pending = 0 '
      'AND EXISTS (SELECT 1 FROM ${StaffAttendanceLocalModel.table} r '
      'WHERE r.id = attendance_id AND r.justification_reason IS NULL)',
      [
        RecordSyncState.failed.dbValue,
        StaffAttendanceDocumentLocalModel.withdrawnCode,
        nowMs,
        id,
      ],
    );
    return kept > 0;
  }

  /// Les pièces que le serveur garde : leurs octets peuvent quitter le poste.
  Future<List<String>> settledIds() async {
    final rows = await _db.query(
      table,
      columns: ['id'],
      where: 'sync_status = ?',
      whereArgs: [RecordSyncState.synced.dbValue],
    );
    return [for (final row in rows) row['id']! as String];
  }

  /// Une pièce des jours [from] → [to], mise en file au plus tard à
  /// [queuedBefore], partira-t-elle encore ? Celle d'un pointage refusé ne
  /// partira pas : elle ne retient rien.
  Future<bool> hasQueuedIn(
    String schoolId, {
    required String from,
    required String to,
    required int queuedBefore,
  }) async {
    final rows = await _db.rawQuery(
      'SELECT 1 FROM $table d '
      "JOIN ${OutboxDao.table} o ON o.id = '$aggregateType:' || d.id "
      'LEFT JOIN ${StaffAttendanceLocalModel.table} r '
      'ON r.id = d.attendance_id '
      'WHERE d.school_id = ? AND d.work_date >= ? AND d.work_date <= ? '
      'AND o.status = ? AND o.created_at <= ? '
      "AND COALESCE(r.sync_status, '') <> ? LIMIT 1",
      [
        schoolId,
        from,
        to,
        OutboxStatus.pending.dbValue,
        queuedBefore,
        RecordSyncState.failed.dbValue,
      ],
    );
    return rows.isNotEmpty;
  }
}
