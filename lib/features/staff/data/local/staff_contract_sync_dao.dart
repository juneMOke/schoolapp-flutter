import 'package:school_app_flutter/features/staff/data/local/staff_contract_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_contract_local_model.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_contract_dto.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';

/// Ce que les accusés des gestes de contrat font aux périodes locales.
class StaffContractSyncDao {
  final Database _db;

  const StaffContractSyncDao(this._db);

  static const String table = StaffContractLocalModel.table;

  /// Où en est la pose de la période, et pourquoi elle a été refusée ; `null`
  /// si le poste ne la connaît plus. Une correction ne part qu'une fois la
  /// période accusée.
  Future<({RecordSyncState state, String? error, String? code})?> poseOf(
    String contractId,
  ) async {
    final rows = await _db.query(
      table,
      columns: ['sync_status', 'sync_error', 'sync_error_code'],
      where: 'id = ?',
      whereArgs: [contractId],
    );
    if (rows.isEmpty) return null;
    final row = rows.single;
    return (
      state: RecordSyncState.fromDb(row['sync_status'] as String?),
      error: row['sync_error'] as String?,
      code: row['sync_error_code'] as String?,
    );
  }

  /// Accusé d'une pose : la période devient celle du serveur.
  Future<void> applyAck(
    StaffContractDeltaDto canonical, {
    required String schoolId,
    required int nowMs,
  }) =>
      StaffContractDao.upsert(_db, canonical, schoolId: schoolId, nowMs: nowMs);

  /// Accusé d'une correction : la période corrigée et son remplaçant, dans une
  /// transaction ; le marqueur local tombe.
  Future<void> applyCorrectionAck({
    required StaffContractDeltaDto corrected,
    required StaffContractDeltaDto? replacement,
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    await StaffContractDao.upsert(
      txn,
      corrected,
      schoolId: schoolId,
      nowMs: nowMs,
    );
    if (replacement != null) {
      await StaffContractDao.upsert(
        txn,
        replacement,
        schoolId: schoolId,
        nowMs: nowMs,
      );
    }
    await txn.update(
      table,
      {'correction_pending_id': null},
      where: 'id = ?',
      whereArgs: [corrected.id],
    );
  });

  /// Refus déterministe d'une pose : la période reste, marquée refusée.
  Future<void> markRejected(
    String contractId, {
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
    whereArgs: [contractId],
  );

  /// Refus d'une correction : la période d'origine revient dans la frise
  /// (marqueur retiré) et porte le refus ; le remplaçant, jamais accepté,
  /// s'efface.
  Future<void> rejectCorrection({
    required String contractId,
    required String? replacementId,
    required String? code,
    required String reason,
    required int nowMs,
  }) => _db.transaction((txn) async {
    await txn.update(
      table,
      {'correction_pending_id': null, 'updated_at': nowMs},
      where: 'id = ?',
      whereArgs: [contractId],
    );
    // Une période que la descente dit déjà corrigée l'a été (accusé perdu) :
    // elle ne porte pas de faux refus.
    await txn.update(
      table,
      {'sync_error': reason, 'sync_error_code': code},
      where: 'id = ? AND corrected_at IS NULL',
      whereArgs: [contractId],
    );
    // Un remplaçant déjà descendu est réel côté serveur (accusé perdu) : il
    // reste. Seul celui qui n'existe que sur le poste s'efface.
    if (replacementId != null) {
      await txn.delete(
        table,
        where: 'id = ? AND sync_status = ?',
        whereArgs: [replacementId, RecordSyncState.pending.dbValue],
      );
    }
  });

  /// La période a été purgée côté serveur (410).
  Future<void> delete(String contractId) =>
      _db.delete(table, where: 'id = ?', whereArgs: [contractId]);
}
