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
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

/// Les marques « à renvoyer » sur ce poste : lecture, geste local (la ligne
/// **et** son entrée d'outbox, dans une transaction), accusé, flux.
///
/// **Le geste local gagne tant qu'il attend** : le flux n'écrase pas une
/// ligne en attente, sans quoi une marque posée hors ligne disparaîtrait
/// avant l'envoi. Les gestes d'une même marque ne s'ordonnent pas : le
/// serveur tranche au dernier écrit (§ 2.0).
class RecoveryMarkDao {
  final Database _db;

  const RecoveryMarkDao(this._db);

  static const String table = 'recovery_marks';
  static const String aggregateType = 'RECOVERY_MARK';
  static const Uuid _uuid = Uuid();

  Future<List<RecoveryMark>> forYear({
    required String schoolId,
    required String academicYearId,
  }) async {
    final rows = await _db.query(
      table,
      where: 'school_id = ? AND academic_year_id = ?',
      whereArgs: [schoolId, academicYearId],
    );
    return [for (final r in rows) _toEntity(r)];
  }

  Future<RecoveryMark?> byId(String id) async {
    final rows = await _db.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : _toEntity(rows.single);
  }

  Future<bool> holds(String id) async => (await byId(id)) != null;

  /// Applique les [gestures] sur leurs lignes et les met en file, tout ou
  /// rien.
  Future<void> write(
    List<RecoveryMarkGesture> gestures, {
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    for (final g in gestures) {
      final existing = await txn.query(
        table,
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [g.markId],
      );
      final values = <String, Object?>{
        'recorded_at': g.recordedAt,
        'sync_status': RecordSyncState.pending.dbValue,
        'sync_error_code': null,
        'updated_at': nowMs,
        ...switch (g.kind) {
          // MARK pose ou remplace la question, et efface une levée.
          RecoveryMarkGestureKind.mark => {
            'fee_codes': jsonEncode(g.feeCodes ?? const <String>[]),
            'rule': g.rule,
            'threshold_in_cents': g.thresholdInCents,
            'threshold_currency': g.thresholdCurrency,
            'marked_at': g.recordedAt,
            'marked_by': null,
            'lifted_at': null,
            'lifted_by': null,
            'lift_reason': null,
          },
          RecoveryMarkGestureKind.lift => {
            'lifted_at': g.recordedAt,
            'lifted_by': null,
            'lift_reason': g.reason,
          },
        },
      };
      if (existing.isEmpty) {
        await txn.insert(table, {
          'id': g.markId,
          'school_id': schoolId,
          'student_id': g.studentId,
          'academic_year_id': g.academicYearId,
          ...values,
        });
      } else {
        await txn.update(table, values, where: 'id = ?', whereArgs: [g.markId]);
      }
      await OutboxDao(txn).enqueue(
        OutboxEntry(
          id: '$aggregateType:${_uuid.v4()}',
          aggregateType: aggregateType,
          aggregateId: g.markId,
          operation: OutboxOperation.upsert,
          payload: jsonEncode(g.toJson()),
          schoolId: schoolId,
          createdAt: nowMs,
        ),
      );
    }
  });

  /// Range l'issue d'un geste. Tant qu'un autre geste de la marque attend,
  /// la ligne reste en attente.
  ///
  /// - APPLIED : la ligne locale est celle du serveur.
  /// - SUPERSEDED : un geste plus récent a gagné ; le flux est rembobiné pour
  ///   le ramener.
  /// - REJECTED : une ligne jamais accusée disparaît ; sinon le flux est
  ///   rembobiné pour rendre la version du serveur.
  Future<void> applyResult(
    RecoveryMarkGesture gesture,
    FollowUpGestureResult result, {
    required String entryId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final others = await FollowUpSyncSupport.hasOtherPending(
      txn,
      aggregateType: aggregateType,
      aggregateId: gesture.markId,
      entryId: entryId,
    );
    final rejected = result.status == FollowUpGestureStatus.rejected;
    if (rejected && !others) {
      final deleted = await txn.delete(
        table,
        where: 'id = ? AND server_updated_at IS NULL',
        whereArgs: [gesture.markId],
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
        whereArgs: [gesture.markId],
      );
    }
    if (result.status != FollowUpGestureStatus.applied) {
      await FollowUpSyncSupport.rewind(txn, kRecoveryMarksResource);
    }
  });

  /// Range une page du flux ; rend le nombre de lignes écrites. Une ligne en
  /// attente d'envoi n'est pas écrasée.
  Future<int> applyPulled(
    List<RecoveryMarkDeltaDto> items, {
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
      final feeCodes = d['feeCodes'];
      await txn.insert(table, {
        'id': item.id,
        'school_id': schoolId,
        'student_id': d['studentId'],
        'academic_year_id': d['academicYearId'],
        'fee_codes': feeCodes is List ? jsonEncode(feeCodes) : null,
        'rule': d['rule'],
        'threshold_in_cents': (d['thresholdInCents'] as num?)?.toInt(),
        'threshold_currency': d['thresholdCurrency'],
        'marked_at': d['markedAt'],
        'marked_by': d['markedBy'],
        'lifted_at': d['liftedAt'],
        'lifted_by': d['liftedBy'],
        'lift_reason': d['liftReason'],
        'recorded_at': d['recordedAt'],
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

  static RecoveryMark _toEntity(Map<String, Object?> r) {
    final rule = RecoveryRuleKind.fromWire(r['rule'] as String?);
    final rawCodes = r['fee_codes'] as String?;
    final codes = rawCodes == null
        ? null
        : (jsonDecode(rawCodes) as List).whereType<String>().toList();
    final cents = r['threshold_in_cents'] as int?;
    final currency = r['threshold_currency'] as String?;
    return RecoveryMark(
      id: r['id'] as String,
      studentId: r['student_id'] as String,
      academicYearId: r['academic_year_id'] as String,
      question: rule == null || codes == null
          ? null
          : RecoveryMarkQuestion(
              feeCodes: codes,
              rule: rule,
              threshold: cents == null || currency == null
                  ? null
                  : Money.parse(cents, currency),
            ),
      markedAt: _instant(r['marked_at']),
      markedBy: r['marked_by'] as String?,
      liftedAt: _instant(r['lifted_at']),
      liftedBy: r['lifted_by'] as String?,
      liftReason: r['lift_reason'] as String?,
      recordedAt: _instant(r['recorded_at']) ?? DateTime.utc(1970),
      syncState: RecordSyncState.fromDb(r['sync_status'] as String?),
    );
  }

  static DateTime? _instant(Object? raw) =>
      raw is String ? DateTime.tryParse(raw) : null;
}
