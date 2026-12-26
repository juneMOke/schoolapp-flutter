import 'package:school_app_flutter/features/expense/data/local/expense_read_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_write_dao.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_receipts.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Lit l'accusé dans l'outbox : c'est elle qui sait, pas l'écran. Relance
/// l'envoi à chaque tour — celui que l'écriture a demandé est sauté si un
/// cycle tournait déjà.
class ExpenseGestureReceiptsImpl implements ExpenseGestureReceipts {
  final Database _db;
  final SyncEngine _engine;
  final Duration _step;
  final int _rounds;

  const ExpenseGestureReceiptsImpl(
    this._db,
    this._engine, {
    Duration step = const Duration(milliseconds: 400),
    int rounds = 20,
  }) : _step = step,
       _rounds = rounds;

  @override
  Future<ExpenseReceipt> ofLatest(String expenseId) async {
    final id = await _latestEntry(expenseId);
    // Purgée après son accusé : il n'y a plus rien à attendre.
    if (id == null) return ExpenseReceipt.accepted;
    for (var round = 0; ; round++) {
      final status = await _statusOf(id);
      if (status == null) return ExpenseReceipt.accepted;
      if (status == OutboxStatus.acked) {
        // Purgée par le serveur (410) : le geste n'a rien décidé.
        return await _exists(expenseId)
            ? ExpenseReceipt.accepted
            : ExpenseReceipt.refused;
      }
      if (status == OutboxStatus.syncError) return ExpenseReceipt.refused;
      if (round >= _rounds) return ExpenseReceipt.sending;
      if (!_engine.isFlushing) _engine.flush().ignore();
      await Future<void>.delayed(_step);
    }
  }

  Future<bool> _exists(String expenseId) async {
    final rows = await _db.query(
      ExpenseReadDao.table,
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [expenseId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<String?> _latestEntry(String expenseId) async {
    final rows = await _db.query(
      OutboxDao.table,
      columns: ['id'],
      where: 'aggregate_type = ? AND aggregate_id = ?',
      whereArgs: [ExpenseWriteDao.gestureAggregateType, expenseId],
      orderBy: 'created_at DESC, rowid DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['id'] as String;
  }

  Future<OutboxStatus?> _statusOf(String id) async {
    final rows = await _db.query(
      OutboxDao.table,
      columns: ['status'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty
        ? null
        : OutboxStatus.fromDbValue(rows.first['status'] as String?);
  }
}
