import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_store.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_delta.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_money_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_rows.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_write_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_thread_dao.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_refusal.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_lww.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Ce que les refus du serveur font à un paiement (contrat Paie v2, §8).
/// Aucun n'efface de l'argent : un versement refusé reste, à régulariser.
class PayrollPaymentRefusalDao {
  final PayrollStore _store;

  PayrollPaymentRefusalDao(DatabaseExecutor db) : _store = PayrollStore(db);

  static const String table = PayrollPaymentDao.table;

  /// Le brouillon [sentClientUpdatedAt] est refusé. `false` : une saisie plus
  /// récente l'a remplacé. Quand l'état a changé ailleurs, la version du
  /// serveur déjà descendue reprend sa place.
  Future<bool> refuseDraft(
    String paymentId, {
    required String sentClientUpdatedAt,
    required String code,
    required String reason,
    required Map<dynamic, dynamic>? details,
    required int nowMs,
  }) => _store.transaction((txn) async {
    final rows = await txn.query(
      table,
      where: 'id = ?',
      whereArgs: [paymentId],
    );
    if (rows.isEmpty ||
        !StaffLww.sameInstant(
          rows.single['client_updated_at'] as String?,
          sentClientUpdatedAt,
        )) {
      return false;
    }
    final server = code == PayrollPaymentRefusal.gestureNotApplicable
        ? PayrollPaymentDelta.decode(rows.single['server_payload'])
        : null;
    if (server != null && server.hasContent) {
      await txn.update(
        table,
        PayrollPaymentRows.serverContent(server),
        where: 'id = ?',
        whereArgs: [paymentId],
      );
      await PayrollPaymentRows.replaceLines(txn, paymentId, server.lines);
    }
    await txn.update(
      table,
      {
        'sync_status':
            (server == null ? RecordSyncState.failed : RecordSyncState.synced)
                .dbValue,
        'sync_error': reason,
        'sync_error_code': code,
        'updated_at': nowMs,
      },
      where: 'id = ?',
      whereArgs: [paymentId],
    );
    await PayrollPaymentDao.applyFoundStatus(txn, table, paymentId, details);
    return true;
  });

  /// Le geste est refusé : il se défait de lui-même à la lecture.
  Future<void> refuseGesture(
    String paymentId,
    String gestureId, {
    required String code,
    required String reason,
    required Map<dynamic, dynamic>? details,
  }) => _store.transaction((txn) async {
    await PayrollThreadDao.markGesture(
      txn,
      gestureId,
      RecordSyncState.failed,
      code: code,
      reason: reason,
      details: details,
    );
    if (code == PayrollPaymentRefusal.gestureNotApplicable) {
      await PayrollPaymentDao.applyFoundStatus(txn, table, paymentId, details);
    }
  });

  /// La déclaration est refusée : le paiement redevient un brouillon, et ce
  /// qui était déjà remis passe « à régulariser ».
  Future<void> refuseDeclaration(
    String paymentId,
    String gestureId, {
    required String code,
    required String reason,
    required Map<dynamic, dynamic>? details,
    required int nowMs,
  }) => _store.transaction((txn) async {
    await PayrollThreadDao.markGesture(
      txn,
      gestureId,
      RecordSyncState.failed,
      code: code,
      reason: reason,
      details: details,
    );
    await txn.update(
      table,
      {
        'circuit': PayrollCircuitKind.validation.wire,
        'review_status': null,
        'sync_status': RecordSyncState.failed.dbValue,
        'sync_error': reason,
        'sync_error_code': code,
        'updated_at': nowMs,
      },
      where: 'id = ?',
      whereArgs: [paymentId],
    );
    if (code == PayrollPaymentRefusal.gestureNotApplicable) {
      await PayrollPaymentDao.applyFoundStatus(txn, table, paymentId, details);
    }
    await PayrollPaymentMoneyDao.settle(
      txn,
      PayrollPaymentWriteDao.declarationEntryId(gestureId),
      RecordSyncState.failed,
      code: code,
      reason: reason,
    );
  });

  /// Supprime sur la tablette un paiement que le serveur n'a jamais reçu : ce
  /// qui pourrait encore partir pour lui est réglé avec.
  Future<void> deleteUnknown(
    String paymentId,
    String gestureId, {
    required int nowMs,
  }) => _store.transaction((txn) async {
    await txn.update(
      table,
      {
        'deleted_at': DateTime.fromMillisecondsSinceEpoch(
          nowMs,
          isUtc: true,
        ).toIso8601String(),
        'updated_at': nowMs,
      },
      where: 'id = ?',
      whereArgs: [paymentId],
    );
    await PayrollThreadDao.markGesture(txn, gestureId, RecordSyncState.synced);
    await txn.update(
      OutboxDao.table,
      {'status': OutboxStatus.acked.dbValue},
      where: 'aggregate_type = ? AND aggregate_id = ?',
      whereArgs: [PayrollOutbox.payment, PayrollOutbox.paymentKey(paymentId)],
    );
  });
}
