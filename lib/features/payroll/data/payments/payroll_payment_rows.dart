import 'dart:convert';

import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_delta.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_state.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Ce qu'un agent a reçu d'un paiement, par origine, versements en file
/// compris. Clé : [PayrollPaymentRows.paidKey].
typedef PayrollLivePaid = Map<String, int>;

/// Le passage entre les tables des paiements et leurs entités.
abstract final class PayrollPaymentRows {
  /// Ce que le serveur seul décide.
  static Map<String, Object?> serverState(PayrollPaymentDelta delta) {
    final raw = delta.raw;
    return {
      'reference': raw.text('reference'),
      'circuit': raw.text('circuit') ?? PayrollCircuitKind.validation.wire,
      'status': delta.status,
      'review_status': raw.text('reviewStatus'),
      'tranche_rank': raw.integer('trancheRank'),
      'self_approved': (raw.flag('selfApproved') ?? false) ? 1 : 0,
      'rejection_reason': raw.text('rejectionReason'),
      'close_reason': raw.text('closeReason'),
      'flag': PayrollPaymentDelta.jsonOf(raw['flag']),
      'declaration': PayrollPaymentDelta.jsonOf(raw['declaration']),
      'server_updated_at': delta.serverUpdatedAt,
      'server_payload': jsonEncode(raw),
      'deleted_at': delta.deletedAt,
    };
  }

  static Map<String, Object?> serverContent(PayrollPaymentDelta delta) {
    final raw = delta.raw;
    return {
      'kind': raw.text('kind'),
      'month': raw.yearMonth('month'),
      'currency': raw.text('currency'),
      'share_percent': raw.integer('sharePercent') ?? 100,
      'rounding_step_in_cents': raw.integer('roundingStepInCents') ?? 1,
      'client_updated_at': delta.clientUpdatedAt ?? '',
      'sync_status': RecordSyncState.synced.dbValue,
      'sync_error': null,
      'sync_error_code': null,
    };
  }

  static Map<String, Object?> localContent(PayrollPayment payment) => {
    'kind': payment.kind.wire,
    'month': payment.month,
    'currency': payment.currency,
    'share_percent': payment.sharePercent,
    'rounding_step_in_cents': payment.roundingStepInCents,
    'client_updated_at': payment.clientUpdatedAt,
    'sync_status': RecordSyncState.pending.dbValue,
    'sync_error': null,
    'sync_error_code': null,
  };

  static List<PayrollPaymentLineRow> rowsOf(PayrollPayment payment) => [
    for (final line in payment.lines)
      (
        staffMemberId: line.staffMemberId,
        adjusted: line.adjusted,
        plannedMode: line.plannedMode?.wire,
        items: [
          for (final item in line.items)
            (
              source: item.source.wire,
              key: item.key,
              dueInCents: item.dueInCents,
              amountInCents: item.amountInCents,
              paidInCents: 0,
              remainingInCents: null,
            ),
        ],
      ),
  ];

  static Future<void> replaceLines(
    DatabaseExecutor txn,
    String paymentId,
    List<PayrollPaymentLineRow> lines,
  ) async {
    for (final table in ['payroll_payment_items', 'payroll_payment_lines']) {
      await txn.delete(table, where: 'payment_id = ?', whereArgs: [paymentId]);
    }
    for (final (position, line) in lines.indexed) {
      await txn.insert('payroll_payment_lines', {
        'payment_id': paymentId,
        'staff_member_id': line.staffMemberId,
        'adjusted': line.adjusted ? 1 : 0,
        'planned_mode': line.plannedMode,
        'position': position,
      });
      for (final (index, item) in line.items.indexed) {
        await txn.insert('payroll_payment_items', {
          'payment_id': paymentId,
          'staff_member_id': line.staffMemberId,
          'source': item.source,
          'item_key': item.key,
          'due_in_cents': item.dueInCents,
          'amount_in_cents': item.amountInCents,
          'paid_in_cents': item.paidInCents,
          'remaining_in_cents': item.remainingInCents,
          'position': index,
        });
      }
    }
  }

  static String paidKey(
    String paymentId,
    String staffMemberId,
    PayrollItemSource source,
    String key,
  ) => '$paymentId|${staffMemberId.toLowerCase()}|${source.wire}|$key';

  /// Ce que chaque paiement a versé d'après les versements de la tablette :
  /// ni refusés, ni annulés — une annulation refusée ne compte pas.
  static Future<PayrollLivePaid> livePaid(
    DatabaseExecutor db,
    String schoolId,
  ) async {
    final failed = RecordSyncState.failed.dbValue;
    String select(String table, String key, PayrollItemSource source) =>
        "SELECT payment_id, staff_member_id, '${source.wire}' AS source, "
        '$key AS item_key, SUM(amount_in_cents) AS total FROM $table '
        'WHERE school_id = ? AND payment_id IS NOT NULL '
        "AND sync_status != '$failed' AND cancelled_at IS NULL "
        "AND (cancellation_id IS NULL OR cancellation_status = '$failed') "
        'GROUP BY payment_id, staff_member_id, $key';
    final rows = await db.rawQuery(
      '${select('payroll_disbursements', 'month', PayrollItemSource.payroll)} '
      'UNION ALL '
      '${select('payroll_manual_arrear_disbursements', 'arrear_id', PayrollItemSource.manual)}',
      [schoolId, schoolId],
    );
    return {
      for (final row in rows)
        paidKey(
          row['payment_id']! as String,
          row['staff_member_id']! as String,
          PayrollItemSource.fromWire(row['source'] as String?),
          row['item_key']! as String,
        ): row['total'] as int? ?? 0,
    };
  }

  static List<PayrollPaymentLine> linesOf(
    String paymentId,
    List<Map<String, Object?>> lines,
    List<Map<String, Object?>> items,
    PayrollLivePaid paid,
  ) => [
    for (final line in lines)
      if (line['payment_id'] == paymentId)
        PayrollPaymentLine(
          staffMemberId: line['staff_member_id']! as String,
          adjusted: line['adjusted'] == 1,
          plannedMode: PayoutMode.fromWire(line['planned_mode'] as String?),
          items: [
            for (final item in items)
              if (item['payment_id'] == paymentId &&
                  item['staff_member_id'] == line['staff_member_id'])
                _item(paymentId, item, paid),
          ],
        ),
  ];

  /// Le plus grand des deux « déjà versé », celui du serveur et celui de la
  /// tablette : les deux flux n'arrivent pas ensemble, et se tromper vers le
  /// haut fait proposer moins, jamais payer deux fois.
  static PayrollPaymentItem _item(
    String paymentId,
    Map<String, Object?> row,
    PayrollLivePaid live,
  ) {
    final source = PayrollItemSource.fromWire(row['source'] as String?);
    final key = row['item_key']! as String;
    final amount = row['amount_in_cents']! as int;
    final server = row['paid_in_cents'] as int? ?? 0;
    final local =
        live[paidKey(
          paymentId,
          row['staff_member_id']! as String,
          source,
          key,
        )] ??
        0;
    final paid = local > server ? local : server;
    final served = row['remaining_in_cents'] as int? ?? amount - server;
    var remaining = served - (paid - server);
    if (remaining > amount - paid) remaining = amount - paid;
    return PayrollPaymentItem(
      source: source,
      key: key,
      dueInCents: row['due_in_cents']! as int,
      amountInCents: amount,
      paidInCents: paid,
      remainingInCents: remaining < 0 ? 0 : remaining,
    );
  }

  static PayrollPayment entity(
    Map<String, Object?> row, {
    required List<PayrollPaymentLine> lines,
    required List<PayrollPaymentGesture> gestures,
    required List<PayrollPaymentProof> proofs,
  }) {
    final server = PayrollPaymentStatus.fromWire(row['status'] as String?);
    final shown = PayrollPaymentState.resolve(server, gestures);
    return PayrollPayment(
      id: row['id']! as String,
      reference: row['reference'] as String?,
      kind: PayrollPaymentKind.fromWire(row['kind'] as String?),
      circuit: PayrollCircuitKind.fromWire(row['circuit'] as String?),
      serverStatus: server,
      status: shown.status,
      isDeleted: shown.isDeleted || row['deleted_at'] != null,
      reviewStatus: PayrollReviewStatus.fromWire(
        row['review_status'] as String?,
      ),
      month: row['month'] as String?,
      currency: row['currency']! as String,
      trancheRank: row['tranche_rank'] as int?,
      sharePercent: row['share_percent']! as int,
      roundingStepInCents: row['rounding_step_in_cents']! as int,
      lines: lines,
      selfApproved: row['self_approved'] == 1,
      rejectionReason: row['rejection_reason'] as String?,
      closeReason: row['close_reason'] as String?,
      flag: flagOf(row['flag']),
      declaration: declarationOf(row['declaration']),
      proofs: proofs,
      gestures: gestures,
      clientUpdatedAt: row['client_updated_at']! as String,
      syncState: RecordSyncState.fromDb(row['sync_status'] as String?),
      syncError: row['sync_error'] as String?,
      syncErrorCode: row['sync_error_code'] as String?,
    );
  }

  static PayrollPaymentFlag? flagOf(Object? stored) {
    final raw = _decode(stored);
    final code = raw?.text('code');
    return code == null
        ? null
        : PayrollPaymentFlag(
            code: code,
            label: raw!.text('label'),
            note: raw.text('note'),
          );
  }

  static PayrollPaymentDeclaration? declarationOf(Object? stored) {
    final raw = _decode(stored);
    final code = raw?.text('approvalMethodCode');
    return code == null
        ? null
        : PayrollPaymentDeclaration(
            approvalMethodCode: code,
            approvalMethodLabel: raw!.text('approvalMethodLabel'),
            note: raw.text('note'),
            alreadyPaid: raw.flag('alreadyPaid') ?? false,
          );
  }

  static Map<dynamic, dynamic>? _decode(Object? stored) {
    if (stored is! String) return null;
    try {
      final raw = jsonDecode(stored);
      return raw is Map ? raw : null;
    } catch (_) {
      return null;
    }
  }
}
