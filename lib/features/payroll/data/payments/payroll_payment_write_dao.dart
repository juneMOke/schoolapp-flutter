import 'dart:convert';

import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_store.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_money_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_rows.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_wire.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_thread_dao.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les écritures locales d'un paiement, chacune avec son entrée d'outbox dans
/// la même transaction.
class PayrollPaymentWriteDao {
  final PayrollStore _store;
  final PayrollThreadDao _thread;

  PayrollPaymentWriteDao(DatabaseExecutor db)
    : _store = PayrollStore(db),
      _thread = PayrollThreadDao(db, PayrollThreadOwner.payment);

  static const String table = PayrollPaymentDao.table;

  static String draftEntryId(String paymentId, String clientUpdatedAt) =>
      PayrollOutbox.saisieId(PayrollOutbox.payment, paymentId, clientUpdatedAt);

  static String gestureEntryId(String gestureId) =>
      PayrollOutbox.entryId(PayrollOutbox.paymentGesture, gestureId);

  static String declarationEntryId(String gestureId) =>
      PayrollOutbox.entryId(PayrollOutbox.paymentDeclaration, gestureId);

  static String proofEntryId(String proofId) =>
      PayrollOutbox.entryId(PayrollOutbox.paymentProof, proofId);

  static String disbursementEntryId(String groupId) =>
      PayrollOutbox.entryId(PayrollOutbox.paymentDisbursement, groupId);

  static PayrollQueued _queued(
    String entryId,
    String type,
    String paymentId,
    Map<String, dynamic> payload,
  ) => PayrollQueued(
    entryId: entryId,
    aggregateType: type,
    aggregateId: PayrollOutbox.paymentKey(paymentId),
    payload: payload,
  );

  Future<void> _writeContent(
    DatabaseExecutor txn,
    PayrollPayment payment, {
    required String schoolId,
    required int nowMs,
    Map<String, Object?> extra = const {},
  }) async {
    final existed = await PayrollStore.upsert(
      txn,
      table,
      {'id': payment.id},
      {
        'school_id': schoolId,
        ...PayrollPaymentRows.localContent(payment),
        ...extra,
        'updated_at': nowMs,
      },
    );
    if (!existed) {
      await txn.update(
        table,
        {'created_at': nowMs},
        where: 'id = ?',
        whereArgs: [payment.id],
      );
    }
    await PayrollPaymentRows.replaceLines(
      txn,
      payment.id,
      PayrollPaymentRows.rowsOf(payment),
    );
  }

  Future<void> saveDraft(
    PayrollPayment payment, {
    required String authorId,
    required String schoolId,
    required int nowMs,
  }) => _store.transaction((txn) async {
    await _writeContent(txn, payment, schoolId: schoolId, nowMs: nowMs);
    await PayrollStore.enqueue(
      txn,
      _queued(
        draftEntryId(payment.id, payment.clientUpdatedAt),
        PayrollOutbox.payment,
        payment.id,
        PayrollEnvelope(
          name: PayrollPaymentWire.payment,
          body: PayrollPaymentBodies.draft(payment),
          authorId: authorId,
        ).toJson(),
      ),
      schoolId: schoolId,
      nowMs: nowMs,
    );
  });

  Future<void> addGesture(
    String paymentId,
    PayrollPaymentGesture gesture,
    PayrollEnvelope request, {
    required String schoolId,
    required int nowMs,
  }) => _store.transaction((txn) async {
    await _thread.insertGesture(
      txn,
      gesture,
      ownerId: paymentId,
      schoolId: schoolId,
      nowMs: nowMs,
    );
    await PayrollStore.enqueue(
      txn,
      _queued(
        gestureEntryId(gesture.id),
        PayrollOutbox.paymentGesture,
        paymentId,
        request.toJson(),
      ),
      schoolId: schoolId,
      nowMs: nowMs,
    );
  });

  /// La déclaration : le contenu, le geste, les preuves et — si l'argent est
  /// déjà remis — les versements, d'un seul tenant. Rien de tout cela ne part
  /// sans le reste, rien ne s'écrit sans le reste.
  Future<void> declare(
    PayrollPayment payment,
    PayrollPaymentGesture gesture,
    PayrollEnvelope request, {
    required List<PayrollPaymentProof> newProofs,
    required List<PayrollMoneyPart> parts,
    required String schoolId,
    required int nowMs,
  }) => _store.transaction((txn) async {
    final entryId = declarationEntryId(gesture.id);
    final declaration = payment.declaration!;
    await _writeContent(
      txn,
      payment,
      schoolId: schoolId,
      nowMs: nowMs,
      extra: {
        'circuit': PayrollCircuitKind.declaration.wire,
        'review_status': payment.reviewStatus?.wire,
        'declaration': jsonEncode({
          'approvalMethodCode': declaration.approvalMethodCode,
          'approvalMethodLabel': declaration.approvalMethodLabel,
          'note': declaration.note,
          'alreadyPaid': declaration.alreadyPaid,
        }),
      },
    );
    await _thread.insertGesture(
      txn,
      gesture,
      ownerId: payment.id,
      schoolId: schoolId,
      nowMs: nowMs,
    );
    for (final proof in newProofs) {
      await _thread.insertProof(
        txn,
        proof,
        ownerId: payment.id,
        schoolId: schoolId,
        nowMs: nowMs,
      );
    }
    await PayrollPaymentMoneyDao.write(
      txn,
      parts,
      paymentId: payment.id,
      entryId: entryId,
      schoolId: schoolId,
      nowMs: nowMs,
    );
    await PayrollStore.enqueue(
      txn,
      _queued(
        entryId,
        PayrollOutbox.paymentDeclaration,
        payment.id,
        request.toJson(),
      ),
      schoolId: schoolId,
      nowMs: nowMs,
    );
  });

  Future<void> addProof(
    String paymentId,
    PayrollPaymentProof proof,
    Map<String, dynamic> payload, {
    required String schoolId,
    required int nowMs,
  }) => _store.transaction((txn) async {
    await _thread.insertProof(
      txn,
      proof,
      ownerId: paymentId,
      schoolId: schoolId,
      nowMs: nowMs,
    );
    await PayrollStore.enqueue(
      txn,
      _queued(
        proofEntryId(proof.id),
        PayrollOutbox.paymentProof,
        paymentId,
        payload,
      ),
      schoolId: schoolId,
      nowMs: nowMs,
    );
  });

  /// Verse à un agent. [guard] relit le reste **dans la transaction** et rend
  /// `false` s'il ne suffit plus : rien n'est alors écrit.
  Future<bool> disburse(
    String paymentId,
    List<PayrollMoneyPart> parts,
    PayrollEnvelope request, {
    required String groupId,
    required String schoolId,
    required int nowMs,
    required Future<bool> Function(DatabaseExecutor txn) guard,
  }) => _store.transaction((txn) async {
    if (!await guard(txn)) return false;
    final entryId = disbursementEntryId(groupId);
    await PayrollPaymentMoneyDao.write(
      txn,
      parts,
      paymentId: paymentId,
      entryId: entryId,
      schoolId: schoolId,
      nowMs: nowMs,
    );
    await PayrollStore.enqueue(
      txn,
      _queued(
        entryId,
        PayrollOutbox.paymentDisbursement,
        paymentId,
        request.toJson(),
      ),
      schoolId: schoolId,
      nowMs: nowMs,
    );
    return true;
  });
}
