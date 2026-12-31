import 'package:school_app_flutter/features/payroll/data/local/payroll_store.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_cancellation.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';

/// L'annulation d'un fait de paie, partagée par les avances et les
/// versements : les mêmes colonnes `cancellation_*` sur les deux tables.
class PayrollCancellationStore {
  final PayrollStore _store;
  final String _table;

  /// L'agrégat d'outbox du fait (`SALARY_ADVANCE`, `PAYROLL_DISBURSEMENT`).
  final String _factType;

  /// L'entrée d'outbox du fait, en SQL sur l'alias `f`, quand elle n'est pas
  /// `<type>:<id>`.
  final String? _entryExpression;

  const PayrollCancellationStore(
    this._store,
    this._table,
    this._factType, {
    String? entryExpression,
  }) : _entryExpression = entryExpression;

  /// Pose l'annulation de [id] et la met en file, dans une transaction.
  Future<void> request(
    String id, {
    required String cancellationId,
    required String reason,
    required PayrollQueued queued,
    required String schoolId,
    required int nowMs,
  }) => _store.transaction((txn) async {
    await txn.update(
      _table,
      {
        'cancellation_id': cancellationId,
        'cancellation_reason': reason,
        'cancellation_status': RecordSyncState.pending.dbValue,
        'cancellation_error': null,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    await PayrollStore.enqueue(txn, queued, schoolId: schoolId, nowMs: nowMs);
  });

  /// L'issue de l'annulation [cancellationId] ; [cancelledAt] = l'instant que
  /// le serveur a retenu, ou celui du poste quand le fait n'était jamais parti.
  Future<void> settle(
    String cancellationId, {
    required bool failed,
    String? reason,
    String? cancelledAt,
  }) => _store.db.update(
    _table,
    {
      'cancellation_status':
          (failed ? RecordSyncState.failed : RecordSyncState.synced).dbValue,
      'cancellation_error': reason,
      if (!failed) 'cancelled_at': cancelledAt,
    },
    where: 'cancellation_id = ?',
    whereArgs: [cancellationId],
  );

  /// Le fait [factId] porte-t-il une annulation qui n'a pas été refusée ?
  /// Alors il ne doit plus partir : la tablette l'a annulé avant que le
  /// serveur ne le connaisse.
  Future<bool> isCancelled(String factId) async {
    final rows = await _store.db.query(
      _table,
      columns: ['cancellation_id', 'cancellation_status', 'cancelled_at'],
      where: 'id = ?',
      whereArgs: [factId],
    );
    if (rows.isEmpty) return false;
    final cancellation = fromRow(rows.single);
    return cancellation != null && !cancellation.isRefused;
  }

  /// Le fait lié à [cancellationId] : `(id, sync_status)`, ou `null`.
  ///
  /// Un versement de paiement n'est tenu pour refusé que si le serveur l'a
  /// refusé. Abandonné par le moteur sans réponse, il est peut-être
  /// enregistré : son annulation attend, au lieu de se clore sur la tablette
  /// et de laisser l'argent vivant au serveur.
  Future<({String id, RecordSyncState state})?> targetOf(
    String cancellationId,
  ) async {
    final grouped = _entryExpression != null;
    final status = PayrollStore.effectiveStatusColumns(
      'f',
      _factType,
      entryExpression: _entryExpression,
    );
    final rows = await _store.db.rawQuery(
      'SELECT f.id, f.sync_status, '
      '${grouped ? 'f.push_entry_id' : 'NULL'} AS push_entry_id, $status '
      'FROM $_table f WHERE f.cancellation_id = ? LIMIT 1',
      [cancellationId],
    );
    if (rows.isEmpty) return null;
    final row = rows.single;
    return (
      id: row['id']! as String,
      state: row['push_entry_id'] == null
          ? PayrollStore.effectiveState(row)
          : RecordSyncState.fromDb(row['sync_status'] as String?),
    );
  }

  /// Colonnes serveur d'une annulation descendue : elle l'emporte sur ce que
  /// la tablette croyait.
  static Map<String, Object?> serverColumns({
    required String? cancelledAt,
    required String? reason,
  }) => cancelledAt == null
      ? const {}
      : {
          'cancelled_at': cancelledAt,
          'cancellation_reason': reason,
          'cancellation_status': RecordSyncState.synced.dbValue,
          'cancellation_error': null,
        };

  static PayrollCancellation? fromRow(Map<String, Object?> row) {
    final id = row['cancellation_id'] as String?;
    final cancelledAt = row['cancelled_at'] as String?;
    if (id == null && cancelledAt == null) return null;
    return PayrollCancellation(
      id: id ?? '',
      reason: row['cancellation_reason'] as String? ?? '',
      cancelledAt: cancelledAt,
      syncState: cancelledAt != null
          ? RecordSyncState.synced
          : RecordSyncState.fromDb(row['cancellation_status'] as String?),
      syncError: row['cancellation_error'] as String?,
    );
  }
}
