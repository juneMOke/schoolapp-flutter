import 'dart:convert';

import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_contract_local_model.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_contract_push_dto.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Écritures locales des contrats — **toujours avec leur entrée d'outbox, dans
/// la même transaction**.
///
/// À l'inverse de la fiche, rien ne se remplace : une pose et une correction
/// sont des gestes, chacun son entrée (`STAFF_CONTRACT:<contrat>`,
/// `STAFF_CONTRACT_CORRECTION:<geste>`). Une période enregistrée ne se réécrit
/// pas.
class StaffContractWriteDao {
  final Database _db;

  const StaffContractWriteDao(this._db);

  static const String table = StaffContractLocalModel.table;
  static const String contractAggregateType = 'STAFF_CONTRACT';
  static const String correctionAggregateType = 'STAFF_CONTRACT_CORRECTION';

  static String contractEntryId(String contractId) =>
      '$contractAggregateType:$contractId';

  static String correctionEntryId(String correctionId) =>
      '$correctionAggregateType:$correctionId';

  /// Pose une période sur le poste et la met en file.
  Future<void> addContract({
    required StaffContractSyncRequestDto request,
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    await txn.insert(
      table,
      StaffContractLocalModel.pendingColumns(
        request.contract,
        staffMemberId: request.staffMemberId,
        schoolId: schoolId,
        nowMs: nowMs,
      ),
    );
    await OutboxDao(txn).enqueue(
      OutboxEntry(
        id: contractEntryId(request.contract.id),
        aggregateType: contractAggregateType,
        aggregateId: request.staffMemberId,
        operation: OutboxOperation.create,
        payload: jsonEncode(request.toJson()),
        schoolId: schoolId,
        createdAt: nowMs,
      ),
    );
  });

  /// Corrige une période sur le poste : elle sort de la frise affichée (le
  /// marqueur local), son remplaçant y entre, et le geste part en file.
  ///
  /// La période corrigée n'est **pas** réécrite : `corrected_at` appartient au
  /// serveur, qui le posera à l'accusé.
  Future<void> correct({
    required StaffContractCorrectionRequestDto request,
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    await txn.update(
      table,
      {'correction_pending_id': request.correctionId, 'updated_at': nowMs},
      where: 'id = ?',
      whereArgs: [request.contractId],
    );
    final replacement = request.replacement;
    if (replacement != null) {
      await txn.insert(
        table,
        StaffContractLocalModel.pendingColumns(
          replacement,
          staffMemberId: request.staffMemberId,
          schoolId: schoolId,
          nowMs: nowMs,
        ),
      );
    }
    await OutboxDao(txn).enqueue(
      OutboxEntry(
        id: correctionEntryId(request.correctionId),
        aggregateType: correctionAggregateType,
        aggregateId: request.staffMemberId,
        operation: OutboxOperation.create,
        payload: jsonEncode(request.toJson()),
        schoolId: schoolId,
        createdAt: nowMs,
      ),
    );
  });

  /// Remet en file une pose refusée : la ligne redevient « en attente » et son
  /// entrée repart, dans la même transaction. Sans effet sur ce qui n'est pas
  /// refusé.
  Future<void> retry(String id, {required int nowMs}) =>
      _db.transaction((txn) async {
        final updated = await txn.update(
          table,
          {
            'sync_status': RecordSyncState.pending.dbValue,
            'sync_error': null,
            'sync_error_code': null,
            'updated_at': nowMs,
          },
          where: 'id = ? AND sync_status = ?',
          whereArgs: [id, RecordSyncState.failed.dbValue],
        );
        if (updated > 0) await OutboxDao(txn).requeue(contractEntryId(id));
      });

  /// Écarte un refus, la ligne et ses envois dans la même transaction.
  ///
  /// Une pose refusée n'existe que sur le poste : elle s'efface, avec les
  /// corrections qui l'attendaient. Si le serveur l'avait finalement (accusé
  /// perdu), la descente la rapporte. Une correction refusée laisse la période
  /// d'origine, sans son motif.
  Future<void> discard(
    String contractId, {
    required String staffMemberId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final rows = await txn.query(
      table,
      columns: ['sync_status', 'sync_error', 'correction_pending_id'],
      where: 'id = ?',
      whereArgs: [contractId],
    );
    if (rows.isEmpty) return;
    final row = rows.single;
    final refusedPose = row['sync_status'] == RecordSyncState.failed.dbValue;
    final refusedCorrection =
        row['sync_error'] != null && row['correction_pending_id'] == null;
    if (!refusedPose && !refusedCorrection) return;
    final corrections = await txn.query(
      OutboxDao.table,
      columns: ['id', 'payload'],
      where: refusedPose
          ? 'aggregate_type = ? AND aggregate_id = ? AND status != ?'
          : 'aggregate_type = ? AND aggregate_id = ? AND status = ?',
      whereArgs: [
        correctionAggregateType,
        staffMemberId,
        (refusedPose ? OutboxStatus.acked : OutboxStatus.syncError).dbValue,
      ],
    );
    for (final entry in corrections) {
      final request = StaffContractCorrectionRequestDto.tryParse(
        jsonDecode(entry['payload']! as String),
      );
      if (request?.contractId != contractId) continue;
      await txn.delete(
        OutboxDao.table,
        where: 'id = ?',
        whereArgs: [entry['id']],
      );
      if (request?.replacement?.id case final replacement?) {
        await txn.delete(
          table,
          where: 'id = ? AND sync_status = ?',
          whereArgs: [replacement, RecordSyncState.pending.dbValue],
        );
      }
    }
    if (refusedPose) {
      await txn.delete(
        OutboxDao.table,
        where: 'id = ?',
        whereArgs: [contractEntryId(contractId)],
      );
      await txn.delete(table, where: 'id = ?', whereArgs: [contractId]);
      return;
    }
    await txn.update(
      table,
      {'sync_error': null, 'sync_error_code': null, 'updated_at': nowMs},
      where: 'id = ?',
      whereArgs: [contractId],
    );
  });
}
