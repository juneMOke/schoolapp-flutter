import 'dart:convert';

import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_payload.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_read_dao.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les pièces qui attendent leur envoi, et l'accusé qui range la liste du
/// serveur sur la dépense.
///
/// Une pièce en attente n'est **pas** écrite dans `expenses.attachments` : un
/// pull, qui réécrit cette colonne, la ferait disparaître jusqu'à l'accusé.
/// Elle se lit dans l'outbox.
class ExpenseAttachmentDao {
  static const String aggregateType = 'EXPENSE_ATTACHMENT';

  final Database _db;

  const ExpenseAttachmentDao(this._db);

  static String entryId(String attachmentId) => '$aggregateType:$attachmentId';

  /// Les pièces en attente d'une dépense, la plus récente par nature.
  Future<List<ExpenseAttachment>> pendingOf(String expenseId) async {
    final rows = await _db.query(
      OutboxDao.table,
      columns: ['payload'],
      where: 'aggregate_type = ? AND aggregate_id = ? AND status = ?',
      whereArgs: [aggregateType, expenseId, OutboxStatus.pending.dbValue],
      orderBy: 'created_at ASC',
    );
    final byKind = <ExpenseAttachmentKind, ExpenseAttachment>{};
    for (final row in rows) {
      try {
        final payload = ExpenseAttachmentPayload.fromJson(
          jsonDecode(row['payload']! as String) as Map<String, dynamic>,
        );
        byKind[payload.kind] = payload.toEntity();
      } catch (_) {
        // Une entrée illisible ne montre rien : son envoi le dira.
      }
    }
    return byKind.values.toList(growable: false);
  }

  /// Le serveur a-t-il accepté cette dépense ? `null` : elle n'est plus ici.
  Future<bool?> isKnownByServer(String expenseId) async {
    final row = await ExpenseReadDao(_db).find(expenseId);
    return row == null ? null : row.expenseNumber != null;
  }

  /// Range la liste servie, et elle seule : l'envoi d'une pièce ne dit rien
  /// des gestes qui attendent encore sur la même dépense.
  Future<void> applyAck(
    String expenseId, {
    required String? attachments,
    required int nowMs,
  }) async {
    if (attachments == null) return;
    await _db.update(
      'expenses',
      {'attachments': attachments, 'updated_at': nowMs},
      where: 'id = ?',
      whereArgs: [expenseId],
    );
  }
}
