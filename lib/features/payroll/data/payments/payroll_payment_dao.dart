import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_store.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_delta.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_rows.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_thread_dao.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_lww.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les paiements tels que la tablette les tient : ce qui descend du serveur,
/// et leur lecture. Les écritures de l'économe et de la direction sont dans
/// `PayrollPaymentWriteDao`.
class PayrollPaymentDao {
  final PayrollStore _store;
  final PayrollThreadDao thread;

  PayrollPaymentDao(DatabaseExecutor db)
    : _store = PayrollStore(db),
      thread = PayrollThreadDao(db, PayrollThreadOwner.payment);

  static const String table = 'payroll_payments';
  static const String linesTable = 'payroll_payment_lines';
  static const String itemsTable = 'payroll_payment_items';

  PayrollStore get store => _store;

  Future<int> applyPulled(
    List<PayrollPaymentDelta> items, {
    required String schoolId,
    required int nowMs,
  }) async {
    if (items.isEmpty || schoolId.isEmpty) return 0;
    await _store.transaction((txn) async {
      for (final item in items) {
        await applyServer(txn, item, schoolId: schoolId, nowMs: nowMs);
      }
    });
    return items.length;
  }

  /// Range la version du serveur. Son état s'applique toujours ; son contenu,
  /// seulement si la tablette n'en a pas un plus récent encore en file.
  ///
  /// [ackedClientUpdatedAt] : le contenu que cette version accuse — celui-là
  /// n'est plus en attente.
  Future<void> applyServer(
    DatabaseExecutor txn,
    PayrollPaymentDelta delta, {
    required String schoolId,
    required int nowMs,
    String? ackedClientUpdatedAt,
  }) async {
    final rows = await txn.query(
      table,
      where: 'id = ?',
      whereArgs: [delta.id],
      limit: 1,
    );
    final current = rows.firstOrNull;
    if (current != null && _isOlder(delta, current)) return;
    if (!delta.hasContent) {
      // Une pierre tombale nue : rien d'autre à dire que la suppression.
      await txn.update(
        table,
        {'deleted_at': delta.deletedAt, 'updated_at': nowMs},
        where: 'id = ?',
        whereArgs: [delta.id],
      );
      return;
    }
    final keepsLocal =
        current != null &&
        await _hasNewerContent(txn, current, delta, ackedClientUpdatedAt);
    await PayrollStore.upsert(
      txn,
      table,
      {'id': delta.id},
      {
        'school_id': schoolId,
        ...PayrollPaymentRows.serverState(delta),
        if (!keepsLocal) ...PayrollPaymentRows.serverContent(delta),
        if (current == null) 'created_at': nowMs,
        'updated_at': nowMs,
      },
    );
    if (!keepsLocal) {
      await PayrollPaymentRows.replaceLines(txn, delta.id, delta.lines);
    }
    await thread.applyGestures(
      txn,
      delta.id,
      delta.gestures,
      schoolId: schoolId,
    );
    await thread.applyProofs(
      txn,
      delta.id,
      delta.proofs,
      schoolId: schoolId,
      nowMs: nowMs,
    );
  }

  /// Rejeu, pages croisées : une version plus ancienne que la nôtre ne
  /// l'écrase pas — quand le serveur date ses versions.
  static bool _isOlder(PayrollPaymentDelta delta, Map<String, Object?> row) {
    final incoming = DateTime.tryParse(delta.serverUpdatedAt ?? '');
    final known = DateTime.tryParse(row['server_updated_at'] as String? ?? '');
    return incoming != null && known != null && incoming.isBefore(known);
  }

  static Future<bool> _hasNewerContent(
    DatabaseExecutor txn,
    Map<String, Object?> row,
    PayrollPaymentDelta delta,
    String? ackedClientUpdatedAt,
  ) async {
    if (row['sync_status'] != RecordSyncState.pending.dbValue) return false;
    final mine = row['client_updated_at'] as String?;
    if (StaffLww.sameInstant(mine, ackedClientUpdatedAt) ||
        StaffLww.sameInstant(mine, delta.clientUpdatedAt)) {
      return false;
    }
    final id = row['id']! as String;
    final queued = await txn.rawQuery(
      'SELECT 1 FROM ${OutboxDao.table} WHERE status = ? AND '
      '(id LIKE ? OR (aggregate_type = ? AND aggregate_id = ?)) LIMIT 1',
      [
        OutboxStatus.pending.dbValue,
        '${PayrollOutbox.payment}:$id@%',
        PayrollOutbox.paymentDeclaration,
        PayrollOutbox.paymentKey(id),
      ],
    );
    return queued.isNotEmpty;
  }

  Future<List<PayrollPayment>> forSchool(String schoolId) async =>
      _read('school_id = ?', [schoolId], schoolId);

  Future<PayrollPayment?> find(String id, {required String schoolId}) async =>
      (await _read('id = ?', [id], schoolId)).firstOrNull;

  Future<List<PayrollPayment>> _read(
    String where,
    List<Object?> args,
    String schoolId,
  ) async {
    final db = _store.db;
    final rows = await db.query(
      table,
      where: where,
      whereArgs: args,
      orderBy: 'created_at DESC, rowid DESC',
    );
    if (rows.isEmpty) return const [];
    final among = 'payment_id IN (SELECT id FROM $table WHERE $where)';
    final lines = await db.query(
      linesTable,
      where: among,
      whereArgs: args,
      orderBy: 'position ASC',
    );
    final items = await db.query(
      itemsTable,
      where: among,
      whereArgs: args,
      orderBy: 'position ASC',
    );
    final paid = await PayrollPaymentRows.livePaid(db, schoolId);
    final gestures = await thread.gestures(schoolId);
    final proofs = await thread.proofs(schoolId);
    return [
      for (final row in rows)
        PayrollPaymentRows.entity(
          row,
          lines: PayrollPaymentRows.linesOf(
            row['id']! as String,
            lines,
            items,
            paid,
          ),
          gestures: gestures[row['id']] ?? const [],
          proofs: proofs[row['id']] ?? const [],
        ),
    ];
  }

  /// Le serveur connaît-il ce paiement ?
  Future<bool> isKnownByServer(String id) async {
    final rows = await _store.db.query(
      table,
      columns: ['id'],
      where: 'id = ? AND server_payload IS NOT NULL',
      whereArgs: [id],
    );
    return rows.isNotEmpty;
  }

  /// Ce que paie ce paiement : un agent, une source, une clé par élément.
  Future<List<({String staff, String source, String key})>> originsOf(
    String id,
  ) async {
    final rows = await _store.db.query(
      itemsTable,
      columns: ['staff_member_id', 'source', 'item_key'],
      where: 'payment_id = ?',
      whereArgs: [id],
    );
    return [
      for (final row in rows)
        (
          staff: row['staff_member_id']! as String,
          source: row['source']! as String,
          key: row['item_key']! as String,
        ),
    ];
  }

  /// Les autres paiements qui touchent un même mois ou un même arriéré : leurs
  /// réserves entrent dans le disponible de celui-ci.
  Future<List<String>> sharingWith(String id) async {
    final rows = await _store.db.rawQuery(
      'SELECT DISTINCT payment_id AS id FROM $itemsTable '
      'WHERE payment_id != ? AND item_key IN '
      '(SELECT item_key FROM $itemsTable WHERE payment_id = ?)',
      [id, id],
    );
    return [for (final row in rows) row['id']! as String];
  }

  /// L'état que le serveur dit avoir trouvé (`GESTURE_NOT_APPLICABLE`).
  static Future<void> applyFoundStatus(
    DatabaseExecutor txn,
    String table,
    String id,
    Map<dynamic, dynamic>? details,
  ) async {
    final status = details?.text('status');
    if (status == null) return;
    await txn.update(
      table,
      // Supprimé ailleurs n'est pas un état : c'est une pierre tombale.
      status == 'DELETED'
          ? {'deleted_at': DateTime.now().toUtc().toIso8601String()}
          : {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
