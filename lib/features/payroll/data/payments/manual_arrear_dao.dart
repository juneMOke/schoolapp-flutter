import 'dart:convert';

import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_store.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_delta.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_rows.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_wire.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_thread_dao.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_refusal.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_lww.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Un arriéré créé à la main tel qu'il descend (contrat §5).
class ManualArrearDelta {
  final Map<dynamic, dynamic> raw;
  final String id;
  final List<String> staffMemberIds;

  const ManualArrearDelta._(this.raw, this.id, this.staffMemberIds);

  bool get hasContent => raw.text('nature') != null;
  String? get deletedAt => raw.instant('deletedAt');

  /// Gardé **tel que reçu** : il repart avec l'approbation, et le navigateur
  /// perdrait ses microsecondes à le relire.
  String get clientUpdatedAt => raw.instant('clientUpdatedAt') == null
      ? ''
      : raw.text('clientUpdatedAt')!;

  static ManualArrearDelta? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    if (id == null) return null;
    final staff = raw.texts('staffMemberIds');
    final complete =
        raw.text('nature') != null &&
        raw.yearMonth('originMonth') != null &&
        raw.text('currency') != null &&
        raw.integer('amountPerStaffInCents') != null &&
        raw.text('status') != null &&
        staff.isNotEmpty;
    if (!complete && raw.instant('deletedAt') == null) return null;
    return ManualArrearDelta._(raw, id, staff);
  }
}

/// Les arriérés créés à la main (`payroll_manual_arrears`).
class ManualArrearDao {
  final PayrollStore _store;
  final PayrollThreadDao thread;

  ManualArrearDao(DatabaseExecutor db)
    : _store = PayrollStore(db),
      thread = PayrollThreadDao(db, PayrollThreadOwner.manualArrear);

  static const String table = 'payroll_manual_arrears';

  static String submitEntryId(String id, String clientUpdatedAt) =>
      PayrollOutbox.saisieId(PayrollOutbox.manualArrear, id, clientUpdatedAt);

  static String declarationEntryId(String gestureId) =>
      PayrollOutbox.entryId(PayrollOutbox.manualArrearDeclaration, gestureId);

  static String gestureEntryId(String gestureId) =>
      PayrollOutbox.entryId(PayrollOutbox.manualArrearGesture, gestureId);

  /// Soumet ou déclare : l'arriéré, ses preuves, le geste de déclaration s'il
  /// y en a un, et l'entrée de la file, ensemble.
  Future<void> send(
    ManualArrear arrear,
    PayrollEnvelope request, {
    required List<PayrollPaymentProof> newProofs,
    PayrollPaymentGesture? declaration,
    required String schoolId,
    required int nowMs,
  }) => _store.transaction((txn) async {
    final existed = await PayrollStore.upsert(
      txn,
      table,
      {'id': arrear.id},
      {
        'school_id': schoolId,
        'nature': arrear.nature.wire,
        'origin_month': arrear.originMonth,
        'currency': arrear.currency,
        'amount_per_staff_in_cents': arrear.amountPerStaffInCents,
        'staff_member_ids': jsonEncode(arrear.staffMemberIds),
        'reason': arrear.reason,
        'circuit': arrear.circuit.wire,
        'client_updated_at': arrear.clientUpdatedAt,
        'sync_status': RecordSyncState.pending.dbValue,
        'sync_error': null,
        'sync_error_code': null,
        'updated_at': nowMs,
      },
    );
    if (!existed) {
      await txn.update(
        table,
        {'created_at': nowMs},
        where: 'id = ?',
        whereArgs: [arrear.id],
      );
    }
    for (final proof in newProofs) {
      await thread.insertProof(
        txn,
        proof,
        ownerId: arrear.id,
        schoolId: schoolId,
        nowMs: nowMs,
      );
    }
    if (declaration != null) {
      await thread.insertGesture(
        txn,
        declaration,
        ownerId: arrear.id,
        schoolId: schoolId,
        nowMs: nowMs,
      );
    }
    final declares = declaration != null;
    await PayrollStore.enqueue(
      txn,
      PayrollQueued(
        entryId: declares
            ? declarationEntryId(declaration.id)
            : submitEntryId(arrear.id, arrear.clientUpdatedAt),
        aggregateType: declares
            ? PayrollOutbox.manualArrearDeclaration
            : PayrollOutbox.manualArrear,
        aggregateId: PayrollOutbox.manualArrearKey(arrear.id),
        payload: request.toJson(),
      ),
      schoolId: schoolId,
      nowMs: nowMs,
    );
  });

  Future<void> addGesture(
    String arrearId,
    PayrollPaymentGesture gesture,
    PayrollEnvelope request, {
    required String schoolId,
    required int nowMs,
  }) => _store.transaction((txn) async {
    await thread.insertGesture(
      txn,
      gesture,
      ownerId: arrearId,
      schoolId: schoolId,
      nowMs: nowMs,
    );
    await PayrollStore.enqueue(
      txn,
      PayrollQueued(
        entryId: gestureEntryId(gesture.id),
        aggregateType: PayrollOutbox.manualArrearGesture,
        aggregateId: PayrollOutbox.manualArrearKey(arrearId),
        payload: request.toJson(),
      ),
      schoolId: schoolId,
      nowMs: nowMs,
    );
  });

  /// Joint une preuve à un arriéré déjà envoyé.
  Future<void> addProof(
    String arrearId,
    PayrollPaymentProof proof,
    PayrollEnvelope request, {
    required String schoolId,
    required int nowMs,
  }) => _store.transaction((txn) async {
    await thread.insertProof(
      txn,
      proof,
      ownerId: arrearId,
      schoolId: schoolId,
      nowMs: nowMs,
    );
    await PayrollStore.enqueue(
      txn,
      PayrollQueued(
        entryId: PayrollOutbox.entryId(
          PayrollOutbox.manualArrearProof,
          proof.id,
        ),
        aggregateType: PayrollOutbox.manualArrearProof,
        aggregateId: PayrollOutbox.manualArrearKey(arrearId),
        payload: request.toJson(),
      ),
      schoolId: schoolId,
      nowMs: nowMs,
    );
  });

  Future<int> applyPulled(
    List<ManualArrearDelta> items, {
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

  /// La version du serveur. Un envoi plus récent encore en file garde son
  /// contenu : seul l'état passe.
  Future<void> applyServer(
    DatabaseExecutor txn,
    ManualArrearDelta delta, {
    required String schoolId,
    required int nowMs,
    String? ackedClientUpdatedAt,
  }) async {
    final raw = delta.raw;
    if (!delta.hasContent) {
      await txn.update(
        table,
        {'deleted_at': delta.deletedAt},
        where: 'id = ?',
        whereArgs: [delta.id],
      );
      return;
    }
    final current = (await txn.query(
      table,
      where: 'id = ?',
      whereArgs: [delta.id],
    )).firstOrNull;
    final mine = current?['client_updated_at'] as String?;
    final keepsLocal =
        current != null &&
        current['sync_status'] == RecordSyncState.pending.dbValue &&
        !StaffLww.sameInstant(mine, ackedClientUpdatedAt) &&
        !StaffLww.sameInstant(mine, raw.instant('clientUpdatedAt'));
    await PayrollStore.upsert(
      txn,
      table,
      {'id': delta.id},
      {
        'school_id': schoolId,
        'reference': raw.text('reference'),
        'status': raw.text('status'),
        'review_status': raw.text('reviewStatus'),
        'self_approved': (raw.flag('selfApproved') ?? false) ? 1 : 0,
        'rejection_reason': raw.text('rejectionReason'),
        'flag': PayrollPaymentDelta.jsonOf(raw['flag']),
        'declaration': PayrollPaymentDelta.jsonOf(raw['declaration']),
        'server_updated_at': raw.instant('serverUpdatedAt'),
        'deleted_at': delta.deletedAt,
        if (!keepsLocal) ...{
          'nature': raw.text('nature'),
          'origin_month': raw.yearMonth('originMonth'),
          'currency': raw.text('currency'),
          'amount_per_staff_in_cents': raw.integer('amountPerStaffInCents'),
          'staff_member_ids': jsonEncode(delta.staffMemberIds),
          'reason': raw.text('reason'),
          'circuit': raw.text('circuit') ?? PayrollCircuitKind.validation.wire,
          'client_updated_at': delta.clientUpdatedAt,
          'sync_status': RecordSyncState.synced.dbValue,
          'sync_error': null,
          'sync_error_code': null,
        },
        if (current == null) 'created_at': nowMs,
        'updated_at': nowMs,
      },
    );
    await thread.applyGestures(
      txn,
      delta.id,
      PayrollPaymentDelta.gesturesOf(raw['gestures']),
      schoolId: schoolId,
    );
    await thread.applyProofs(
      txn,
      delta.id,
      PayrollPaymentDelta.proofsOf(raw['proofs']),
      schoolId: schoolId,
      nowMs: nowMs,
    );
  }

  /// L'envoi est refusé : la saisie se rouvre. `false` : un envoi plus récent
  /// l'a remplacé.
  Future<bool> refuseSend(
    String arrearId, {
    required String sentClientUpdatedAt,
    required String code,
    required String reason,
    required Map<dynamic, dynamic>? details,
    String? declarationGestureId,
  }) => _store.transaction((txn) async {
    if (declarationGestureId != null) {
      await PayrollThreadDao.markGesture(
        txn,
        declarationGestureId,
        RecordSyncState.failed,
        code: code,
        reason: reason,
        details: details,
      );
    }
    final rows = await txn.query(
      table,
      columns: ['client_updated_at'],
      where: 'id = ?',
      whereArgs: [arrearId],
    );
    if (rows.isEmpty ||
        !StaffLww.sameInstant(
          rows.single['client_updated_at'] as String?,
          sentClientUpdatedAt,
        )) {
      return false;
    }
    await txn.update(
      table,
      {
        'sync_status': RecordSyncState.failed.dbValue,
        'sync_error': reason,
        'sync_error_code': code,
      },
      where: 'id = ?',
      whereArgs: [arrearId],
    );
    // Soumis ailleurs entre-temps : son état est celui du serveur.
    if (code == PayrollPaymentRefusal.gestureNotApplicable) {
      await PayrollPaymentDao.applyFoundStatus(txn, table, arrearId, details);
    }
    return true;
  });

  Future<void> refuseGesture(
    String arrearId,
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
      await PayrollPaymentDao.applyFoundStatus(txn, table, arrearId, details);
    }
  });

  Future<List<ManualArrear>> forSchool(String schoolId) async {
    final rows = await _store.db.query(
      table,
      where: 'school_id = ?',
      whereArgs: [schoolId],
      orderBy: 'origin_month ASC, created_at ASC',
    );
    if (rows.isEmpty) return const [];
    final gestures = await thread.gestures(schoolId);
    final proofs = await thread.proofs(schoolId);
    final paid = await _paid(schoolId);
    return [
      for (final row in rows)
        _entity(
          row,
          gestures: gestures[row['id']] ?? const [],
          proofs: proofs[row['id']] ?? const [],
          paid: paid[row['id']] ?? const {},
        ),
    ];
  }

  Future<ManualArrear?> find(String id, {required String schoolId}) async =>
      (await forSchool(schoolId)).where((a) => a.id == id).firstOrNull;

  Future<Map<String, Map<String, int>>> _paid(String schoolId) async {
    final failed = RecordSyncState.failed.dbValue;
    final rows = await _store.db.rawQuery(
      'SELECT arrear_id, lower(staff_member_id) AS staff, '
      'SUM(amount_in_cents) AS total '
      'FROM payroll_manual_arrear_disbursements WHERE school_id = ? '
      "AND sync_status != '$failed' AND cancelled_at IS NULL "
      "AND (cancellation_id IS NULL OR cancellation_status = '$failed') "
      'GROUP BY arrear_id, lower(staff_member_id)',
      [schoolId],
    );
    final result = <String, Map<String, int>>{};
    for (final row in rows) {
      (result[row['arrear_id']! as String] ??= {})[row['staff']! as String] =
          row['total'] as int? ?? 0;
    }
    return result;
  }

  static ManualArrear _entity(
    Map<String, Object?> row, {
    required List<PayrollPaymentGesture> gestures,
    required List<PayrollPaymentProof> proofs,
    required Map<String, int> paid,
  }) {
    final status = row['status'] as String?;
    return ManualArrear(
      id: row['id']! as String,
      reference: row['reference'] as String?,
      nature: ManualArrearNature.fromWire(row['nature'] as String?),
      originMonth: row['origin_month']! as String,
      currency: row['currency']! as String,
      amountPerStaffInCents: row['amount_per_staff_in_cents']! as int,
      staffMemberIds: (jsonDecode(row['staff_member_ids']! as String) as List)
          .cast<String>(),
      reason: row['reason'] as String?,
      serverStatus: status == null ? null : ManualArrearStatus.fromWire(status),
      circuit: PayrollCircuitKind.fromWire(row['circuit'] as String?),
      reviewStatus: PayrollReviewStatus.fromWire(
        row['review_status'] as String?,
      ),
      selfApproved: row['self_approved'] == 1,
      rejectionReason: row['rejection_reason'] as String?,
      flag: PayrollPaymentRows.flagOf(row['flag']),
      declaration: PayrollPaymentRows.declarationOf(row['declaration']),
      proofs: proofs,
      gestures: gestures,
      paidByStaff: paid,
      clientUpdatedAt: row['client_updated_at']! as String,
      isDeleted: row['deleted_at'] != null,
      syncState: RecordSyncState.fromDb(row['sync_status'] as String?),
      syncError: row['sync_error'] as String?,
      syncErrorCode: row['sync_error_code'] as String?,
    );
  }
}
