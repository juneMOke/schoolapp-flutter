import 'package:school_app_flutter/core/offline/author_ref_dto.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_store.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_delta.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_refusal_json.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// À quoi appartient un fil de gestes et de preuves.
enum PayrollThreadOwner {
  payment('PAYMENT', PayrollOutbox.paymentGesture, PayrollOutbox.paymentProof),
  manualArrear(
    'MANUAL_ARREAR',
    PayrollOutbox.manualArrearGesture,
    // Un arriéré n'a pas de route d'ajout : ses preuves partent avec lui.
    PayrollOutbox.manualArrearDeclaration,
  );

  const PayrollThreadOwner(this.dbValue, this.gestureType, this.proofType);
  final String dbValue;
  final String gestureType;
  final String proofType;
}

/// Le fil d'un paiement ou d'un arriéré créé à la main : ses gestes et ses
/// preuves.
///
/// Le serveur fait foi sur ce qu'il a enregistré : chaque descente remplace la
/// partie accusée du fil. Ce qui attend, et ce qui a été refusé, n'est jamais
/// touché par elle.
class PayrollThreadDao {
  final PayrollStore _store;
  final PayrollThreadOwner owner;

  PayrollThreadDao(DatabaseExecutor db, this.owner) : _store = PayrollStore(db);

  static const String gesturesTable = 'payroll_payment_gestures';
  static const String proofsTable = 'payroll_payment_proofs';

  Future<void> insertGesture(
    DatabaseExecutor txn,
    PayrollPaymentGesture gesture, {
    required String ownerId,
    required String schoolId,
    required int nowMs,
  }) => txn.insert(gesturesTable, {
    'id': gesture.id,
    'school_id': schoolId,
    'owner_kind': owner.dbValue,
    'owner_id': ownerId,
    'kind': gesture.kind.wire,
    'reason': gesture.reason,
    'flag_reason_code': gesture.flagReasonCode,
    'recorded_at': gesture.at,
    'author_id': gesture.authorId,
    'author_name': gesture.authorName,
    'needs_receipt': gesture.needsReceipt ? 1 : 0,
    'sync_status': RecordSyncState.pending.dbValue,
    'created_at': nowMs,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  static Future<void> markGesture(
    DatabaseExecutor txn,
    String gestureId,
    RecordSyncState state, {
    String? code,
    String? reason,
    Map<dynamic, dynamic>? details,
  }) => txn.update(
    gesturesTable,
    {
      'sync_status': state.dbValue,
      'sync_error': reason,
      'sync_error_code': code,
      'refusal_details': PayrollRefusalJson.encode(details),
    },
    where: 'id = ?',
    whereArgs: [gestureId],
  );

  /// Remplace la partie accusée du fil par celle du serveur. Un geste de la
  /// tablette qui y figure est accusé, même si l'accusé s'est perdu.
  Future<void> applyGestures(
    DatabaseExecutor txn,
    String ownerId,
    List<PayrollGestureRow> gestures, {
    required String schoolId,
  }) async {
    if (gestures.isEmpty) return;
    await txn.delete(
      gesturesTable,
      where: 'owner_kind = ? AND owner_id = ? AND sync_status = ?',
      whereArgs: [owner.dbValue, ownerId, RecordSyncState.synced.dbValue],
    );
    for (final (index, gesture) in gestures.indexed) {
      final AuthorRefDto? by = gesture.by;
      await txn.insert(gesturesTable, {
        'id': gesture.id ?? '$ownerId#$index',
        'school_id': schoolId,
        'owner_kind': owner.dbValue,
        'owner_id': ownerId,
        'kind': gesture.kind,
        'reason': gesture.reason,
        'recorded_at': gesture.at,
        'author_id': by?.id,
        'author_name': by?.name,
        'sync_status': RecordSyncState.synced.dbValue,
        'created_at': index,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<void> insertProof(
    DatabaseExecutor txn,
    PayrollPaymentProof proof, {
    required String ownerId,
    required String schoolId,
    required int nowMs,
  }) => txn.insert(proofsTable, {
    'id': proof.id,
    'school_id': schoolId,
    'owner_kind': owner.dbValue,
    'owner_id': ownerId,
    'file_name': proof.fileName,
    'content_type': proof.contentType,
    'size_bytes': proof.sizeBytes,
    'added_at': proof.addedAt,
    'sync_status': RecordSyncState.pending.dbValue,
    'created_at': nowMs,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  static Future<void> markProof(
    DatabaseExecutor txn,
    String proofId,
    RecordSyncState state, {
    String? code,
    String? reason,
  }) => txn.update(
    proofsTable,
    {
      'sync_status': state.dbValue,
      'sync_error': reason,
      'sync_error_code': code,
    },
    where: 'id = ?',
    whereArgs: [proofId],
  );

  Future<void> applyProofs(
    DatabaseExecutor txn,
    String ownerId,
    List<PayrollProofRow>? proofs, {
    required String schoolId,
    required int nowMs,
  }) async {
    if (proofs == null) return;
    await txn.delete(
      proofsTable,
      where: 'owner_kind = ? AND owner_id = ? AND sync_status = ?',
      whereArgs: [owner.dbValue, ownerId, RecordSyncState.synced.dbValue],
    );
    for (final proof in proofs) {
      await txn.insert(proofsTable, {
        'id': proof.id,
        'school_id': schoolId,
        'owner_kind': owner.dbValue,
        'owner_id': ownerId,
        'file_name': proof.fileName,
        'content_type': proof.contentType,
        'size_bytes': proof.sizeBytes,
        'added_at': proof.addedAt,
        'sync_status': RecordSyncState.synced.dbValue,
        'created_at': nowMs,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  /// Les fils de l'école, par propriétaire, dans l'ordre des gestes.
  Future<Map<String, List<PayrollPaymentGesture>>> gestures(
    String schoolId,
  ) async {
    // Une déclaration que le moteur a abandonnée sans réponse n'est pas une
    // déclaration refusée : le serveur l'a peut-être, et l'argent est sorti.
    // Elle reste en attente, à relancer depuis la feuille des envois.
    final entry =
        "CASE g.kind WHEN '${PayrollPaymentGestureKind.declare.wire}' THEN '' "
        "ELSE '${owner.gestureType}:' || g.id END";
    final rows = await _store.db.rawQuery(
      'SELECT g.*, '
      '${PayrollStore.effectiveStatusColumns('g', owner.gestureType, entryExpression: entry)} '
      'FROM $gesturesTable g WHERE g.school_id = ? AND g.owner_kind = ? '
      'ORDER BY g.recorded_at ASC, g.created_at ASC, g.rowid ASC',
      [schoolId, owner.dbValue],
    );
    final result = <String, List<PayrollPaymentGesture>>{};
    for (final row in rows) {
      (result[row['owner_id']! as String] ??= []).add(
        PayrollPaymentGesture(
          id: row['id']! as String,
          kind: PayrollPaymentGestureKind.fromWire(row['kind'] as String?),
          at: row['recorded_at']! as String,
          authorId: row['author_id'] as String?,
          authorName: row['author_name'] as String?,
          reason: row['reason'] as String?,
          flagReasonCode: row['flag_reason_code'] as String?,
          needsReceipt: row['needs_receipt'] == 1,
          syncState: PayrollStore.effectiveState(row),
          syncError: PayrollStore.effectiveError(row),
          syncErrorCode: row['sync_error_code'] as String?,
          refusal: PayrollRefusalJson.decode(row['refusal_details']),
        ),
      );
    }
    return result;
  }

  Future<Map<String, List<PayrollPaymentProof>>> proofs(String schoolId) async {
    final rows = await _store.db.query(
      proofsTable,
      where: 'school_id = ? AND owner_kind = ?',
      whereArgs: [schoolId, owner.dbValue],
      orderBy: 'created_at ASC, rowid ASC',
    );
    final result = <String, List<PayrollPaymentProof>>{};
    for (final row in rows) {
      (result[row['owner_id']! as String] ??= []).add(proofOf(row));
    }
    return result;
  }

  static PayrollPaymentProof proofOf(Map<String, Object?> row) =>
      PayrollPaymentProof(
        id: row['id']! as String,
        fileName: row['file_name'] as String?,
        contentType: row['content_type']! as String,
        sizeBytes: row['size_bytes'] as int? ?? 0,
        addedAt: row['added_at'] as String?,
        syncState: RecordSyncState.fromDb(row['sync_status'] as String?),
        syncErrorCode: row['sync_error_code'] as String?,
      );
}
