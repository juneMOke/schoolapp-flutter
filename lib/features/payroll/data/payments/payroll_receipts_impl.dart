import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_thread_dao.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Lit l'accusé dans la file d'envoi, qui seule le sait, et relance l'envoi à
/// chaque tour — le même procédé que les Dépenses.
class PayrollReceiptsImpl implements PayrollReceipts {
  final Database _db;
  final SyncEngine _engine;
  final Duration _step;
  final int _rounds;

  const PayrollReceiptsImpl(
    this._db,
    this._engine, {
    Duration step = const Duration(milliseconds: 400),
    int rounds = 20,
  }) : _step = step,
       _rounds = rounds;

  static const List<String> _types = [
    PayrollOutbox.paymentGesture,
    PayrollOutbox.paymentDeclaration,
    PayrollOutbox.manualArrearGesture,
    PayrollOutbox.manualArrearDeclaration,
  ];

  Future<bool> _isRefused(String gestureId) async {
    final rows = await _db.query(
      PayrollThreadDao.gesturesTable,
      columns: ['id'],
      where: 'id = ? AND sync_status = ?',
      whereArgs: [gestureId, RecordSyncState.failed.dbValue],
    );
    return rows.isNotEmpty;
  }

  @override
  Future<PayrollReceipt> ofGesture(String gestureId) async {
    for (var round = 0; ; round++) {
      final rows = await _db.query(
        OutboxDao.table,
        columns: ['status'],
        where: 'id IN (${List.filled(_types.length, '?').join(', ')})',
        whereArgs: [
          for (final type in _types) PayrollOutbox.entryId(type, gestureId),
        ],
      );
      // Purgée après son accusé : il n'y a plus rien à attendre.
      if (rows.isEmpty) return PayrollReceipt.accepted;
      switch (OutboxStatus.fromDbValue(rows.first['status'] as String?)) {
        case OutboxStatus.acked:
          return PayrollReceipt.accepted;
        case OutboxStatus.syncError:
          // Abandonné par le moteur sans réponse n'est pas refusé : le serveur
          // l'a peut-être enregistré.
          return await _isRefused(gestureId)
              ? PayrollReceipt.refused
              : PayrollReceipt.sending;
        case _:
          break;
      }
      if (round >= _rounds) return PayrollReceipt.sending;
      if (!_engine.isFlushing) _engine.flush().ignore();
      await Future<void>.delayed(_step);
    }
  }
}
