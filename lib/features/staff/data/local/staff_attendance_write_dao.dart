import 'dart:convert';

import 'package:school_app_flutter/core/database/schema/staff_attendance_schema.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_document_local_model.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_local_model.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_dto.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';

/// Écritures locales des pointages — **toujours avec leur entrée d'outbox,
/// dans la même transaction**.
///
/// L'identifiant d'entrée est **déterministe** (`STAFF_ATTENDANCE:<id>`) :
/// modifier un pointage encore en file remplace son entrée par l'état final.
/// La file garde au plus un envoi par agent et par jour.
class StaffAttendanceWriteDao {
  final Database _db;

  const StaffAttendanceWriteDao(this._db);

  static const String table = StaffAttendanceLocalModel.table;
  static const String aggregateType = 'STAFF_ATTENDANCE';

  static String entryId(String recordId) => '$aggregateType:$recordId';

  /// Enregistre les pointages et les met en file, tous ou aucun.
  ///
  /// [keepRank] : les pointages d'un jour **validé** dont seule la
  /// justification change. S'ils attendaient encore leur envoi, ils gardent
  /// leur rang : rajeunis, ils partiraient après la validation du jour, et le
  /// serveur refuserait le statut qu'ils portent (`DAY_LOCKED`).
  ///
  /// Leur instant **recule d'une milliseconde** : le moteur reconnaît à
  /// l'instant changé une entrée remplacée pendant son envoi. Gardé tel quel,
  /// l'accusé de l'ancien contenu effacerait le motif jamais parti.
  Future<void> save(
    List<StaffAttendanceSyncRequestDto> requests, {
    required String schoolId,
    required int nowMs,
    Set<String> keepRank = const {},
  }) => _db.transaction((txn) async {
    final outbox = OutboxDao(txn);
    for (final request in requests) {
      final record = request.staffAttendance;
      final content = {
        ...StaffAttendanceLocalModel.contentColumns(record),
        'sync_status': RecordSyncState.pending.dbValue,
        'sync_error': null,
        'sync_error_code': null,
        'updated_at': nowMs,
      };
      final updated = await txn.update(
        table,
        content,
        where: 'id = ?',
        whereArgs: [record.id],
      );
      if (updated == 0) {
        await txn.insert(table, {
          'id': record.id,
          'school_id': schoolId,
          ...content,
        });
      }
      // Le motif retiré ici emporte la pièce : ce poste n'a plus à la garder.
      if (record.justificationReason == null) {
        await txn.update(
          StaffAttendanceDocumentLocalModel.table,
          {'deposited_here': 0},
          where: 'attendance_id = ?',
          whereArgs: [record.id],
        );
      } else {
        // Justifiée, l'absence n'est plus « à retenir » : lui retirer son
        // motif la remettra « à trancher » (Récapitulatif pour la paie).
        await txn.delete(
          hrAbsenceRetentionsTable.name,
          where: 'school_id = ? AND staff_member_id = ? AND work_date = ?',
          whereArgs: [schoolId, record.staffMemberId, record.workDate],
        );
      }
      await outbox.enqueue(
        OutboxEntry(
          id: entryId(record.id),
          aggregateType: aggregateType,
          aggregateId: record.staffMemberId,
          operation: OutboxOperation.upsert,
          payload: jsonEncode(request.toJson()),
          schoolId: schoolId,
          createdAt: keepRank.contains(record.id)
              ? await _justAhead(txn, record.id) ?? nowMs
              : nowMs,
        ),
      );
    }
  });

  /// Le rang d'un pointage qui attend encore, une milliseconde plus tôt ;
  /// `null` s'il n'attend rien.
  static Future<int?> _justAhead(DatabaseExecutor txn, String recordId) async {
    final rows = await txn.query(
      OutboxDao.table,
      columns: ['created_at'],
      where: 'id = ? AND status = ?',
      whereArgs: [entryId(recordId), OutboxStatus.pending.dbValue],
    );
    final queuedAt = rows.firstOrNull?['created_at'] as int?;
    return queuedAt == null ? null : queuedAt - 1;
  }
}
