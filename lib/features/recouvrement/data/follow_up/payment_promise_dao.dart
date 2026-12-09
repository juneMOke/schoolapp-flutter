import 'dart:convert';

import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/follow_up_sync_support.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_dto.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_gestures.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

/// Les promesses de paiement sur ce poste — même discipline que
/// `RecoveryMarkDao` : geste et entrée d'outbox dans une transaction, ligne
/// en attente jamais écrasée par le flux.
class PaymentPromiseDao {
  final Database _db;

  const PaymentPromiseDao(this._db);

  static const String table = 'payment_promises';
  static const String aggregateType = 'PAYMENT_PROMISE';
  static const Uuid _uuid = Uuid();

  /// Toutes les promesses de l'année, annulées comprises.
  Future<List<PaymentPromise>> forYear({
    required String schoolId,
    required String academicYearId,
  }) async {
    final rows = await _db.query(
      table,
      where: 'school_id = ? AND academic_year_id = ?',
      whereArgs: [schoolId, academicYearId],
      orderBy: 'recorded_at DESC',
    );
    return [for (final r in rows) _toEntity(r)];
  }

  /// La promesse vivante de l'élève, s'il en a une : la plus récente non
  /// annulée.
  Future<PaymentPromise?> liveOf({
    required String studentId,
    required String academicYearId,
  }) async {
    final rows = await _db.query(
      table,
      where:
          'student_id = ? AND academic_year_id = ? '
          'AND cancelled_at IS NULL AND promised_for IS NOT NULL',
      whereArgs: [studentId, academicYearId],
      orderBy: 'recorded_at DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : _toEntity(rows.single);
  }

  Future<bool> holds(String id) async => (await _db.query(
    table,
    columns: ['id'],
    where: 'id = ?',
    whereArgs: [id],
    limit: 1,
  )).isNotEmpty;

  /// Applique [gesture] sur sa ligne et le met en file.
  Future<void> write(
    PaymentPromiseGesture gesture, {
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final g = gesture;
    final values = <String, Object?>{
      'recorded_at': g.recordedAt,
      'sync_status': RecordSyncState.pending.dbValue,
      'sync_error_code': null,
      'updated_at': nowMs,
      ...switch (g.kind) {
        PaymentPromiseGestureKind.set => {
          'promised_for': g.promisedFor,
          'amount_in_cents': g.amountInCents,
          'currency': g.currency,
          'note': g.note,
          'recorded_by': null,
        },
        PaymentPromiseGestureKind.cancel => {
          'cancelled_at': g.recordedAt,
          'cancelled_by': null,
          'cancel_reason': g.reason,
        },
      },
    };
    final updated = await txn.update(
      table,
      values,
      where: 'id = ?',
      whereArgs: [g.id],
    );
    if (updated == 0) {
      await txn.insert(table, {
        'id': g.id,
        'school_id': schoolId,
        'student_id': g.studentId,
        'academic_year_id': g.academicYearId,
        ...values,
      });
    }
    await OutboxDao(txn).enqueue(
      OutboxEntry(
        id: '$aggregateType:${_uuid.v4()}',
        aggregateType: aggregateType,
        aggregateId: g.id,
        operation: OutboxOperation.upsert,
        payload: jsonEncode(g.toJson()),
        schoolId: schoolId,
        createdAt: nowMs,
      ),
    );
  });

  /// Range l'issue d'un geste. Tout ce qui n'est pas « appliqué tel quel »
  /// rembobine le flux : un SET appliqué mais **annulé** a perdu contre la
  /// promesse d'un autre poste, et la ligne locale ne le sait pas encore.
  Future<void> applyResult(
    PaymentPromiseGesture gesture,
    FollowUpGestureResult result, {
    required String entryId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final others = await FollowUpSyncSupport.hasOtherPending(
      txn,
      aggregateType: aggregateType,
      aggregateId: gesture.id,
      entryId: entryId,
    );
    final rejected = result.status == FollowUpGestureStatus.rejected;
    if (rejected && !others) {
      final deleted = await txn.delete(
        table,
        where: 'id = ? AND server_updated_at IS NULL',
        whereArgs: [gesture.id],
      );
      if (deleted > 0) return;
    }
    if (!others) {
      await txn.update(
        table,
        {
          'sync_status': RecordSyncState.synced.dbValue,
          'sync_error_code': rejected ? result.code : null,
          'updated_at': nowMs,
        },
        where: 'id = ?',
        whereArgs: [gesture.id],
      );
    }
    final asSent =
        result.status == FollowUpGestureStatus.applied &&
        result.cancelled == (gesture.kind == PaymentPromiseGestureKind.cancel);
    if (!asSent) {
      await FollowUpSyncSupport.rewind(txn, kPaymentPromisesResource);
    }
  });

  /// Range une page du flux ; une ligne en attente n'est pas écrasée.
  Future<int> applyPulled(
    List<PaymentPromiseDeltaDto> items, {
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    var written = 0;
    for (final item in items) {
      final d = item.raw;
      final pending = await txn.query(
        table,
        columns: ['id'],
        where: 'id = ? AND sync_status = ?',
        whereArgs: [item.id, RecordSyncState.pending.dbValue],
      );
      if (pending.isNotEmpty) continue;
      final amount = d['amount'];
      await txn.insert(table, {
        'id': item.id,
        'school_id': schoolId,
        'student_id': d['studentId'],
        'academic_year_id': d['academicYearId'],
        'promised_for': d['promisedFor'],
        'amount_in_cents': amount is Map
            ? (amount['amountInCents'] as num?)?.toInt()
            : null,
        'currency': amount is Map ? amount['currency'] : null,
        'note': d['note'],
        'recorded_at': d['recordedAt'],
        'recorded_by': d['recordedBy'],
        'cancelled_at': d['cancelledAt'],
        'cancelled_by': d['cancelledBy'],
        'cancel_reason': d['cancelReason'],
        // Marque « déjà vue du serveur » : un refus ne l'efface plus.
        'server_updated_at': d['recordedAt'],
        'sync_status': RecordSyncState.synced.dbValue,
        'sync_error_code': null,
        'updated_at': nowMs,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      written++;
    }
    return written;
  });

  static PaymentPromise _toEntity(Map<String, Object?> r) {
    final cents = r['amount_in_cents'] as int?;
    final currency = r['currency'] as String?;
    final day = r['promised_for'] as String?;
    return PaymentPromise(
      id: r['id'] as String,
      studentId: r['student_id'] as String,
      academicYearId: r['academic_year_id'] as String,
      promisedFor: day == null ? null : DateTime.tryParse(day),
      amount: cents == null || currency == null
          ? null
          : Money.parse(cents, currency),
      note: r['note'] as String?,
      recordedAt: _instant(r['recorded_at']) ?? DateTime.utc(1970),
      recordedBy: r['recorded_by'] as String?,
      cancelledAt: _instant(r['cancelled_at']),
      cancelledBy: r['cancelled_by'] as String?,
      cancelReason: r['cancel_reason'] as String?,
      syncState: RecordSyncState.fromDb(r['sync_status'] as String?),
    );
  }

  static DateTime? _instant(Object? raw) =>
      raw is String ? DateTime.tryParse(raw) : null;
}
