import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_money_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_outbox_handler.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_wire.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_write_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_proof_sender.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_gesture_outbox_handler.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_push_failure.dart';

/// `PAYROLL_PAYMENT_DECLARATION` — un paiement autorisé hors de l'application,
/// ses preuves, et l'argent s'il est déjà remis : tout passe ou rien.
///
/// Refusée, elle rend le paiement au brouillon ; l'argent déjà remis passe « à
/// régulariser ». Une simple absence d'accusé n'est **jamais** un refus : le
/// serveur a peut-être tout enregistré, et le rejeu, sous les mêmes
/// identifiants, rendra le même état.
class PayrollPaymentDeclarationHandler extends PayrollPaymentOutboxHandler {
  final PayrollProofSender _proofs;

  PayrollPaymentDeclarationHandler({
    required PayrollProofSender proofs,
    required super.api,
    required super.payments,
    required super.refusals,
    required super.disbursements,
    required super.outbox,
    required super.currentUser,
    required super.extras,
    super.now,
  }) : _proofs = proofs;

  @override
  String get aggregateType => PayrollOutbox.paymentDeclaration;

  @override
  String get envelope => PayrollPaymentWire.declarationPart;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kPayrollDeclareAccess;

  @override
  Set<String> waitsForAnyOf(PayrollEnvelope request) => {
    ...PayrollPaymentOutboxHandler.staffInputs,
    if (request.body['payrollExpected'] != null)
      ...PayrollGestureOutboxHandler.calculationInputs,
  };

  @override
  Future<Map<String, Set<String>>> waitsForOthers(
    PayrollEnvelope request,
  ) async => {
    ...linkedTo(
      PayrollPaymentOutboxHandler.originsOf(
        PayrollPaymentOutboxHandler.contentOf(request),
      ),
    ),
    ...await sharingWith(paymentIdOf(request)),
  };

  static String _gestureId(PayrollEnvelope request) =>
      request.body.text('gestureId') ?? '';

  @override
  Future<void> send(PayrollEnvelope request, String schoolId) async {
    final files = await _proofs.load(
      request.body.texts(PayrollPaymentWire.proofIds),
    );
    final ack = await api.declare(
      extras,
      PayrollEnvelope(
        name: envelope,
        body: {
          ...request.body,
          // Ce qui est joint, dans l'ordre des fichiers.
          PayrollPaymentWire.proofIds: [for (final file in files) file.id],
        },
        authorId: request.authorId,
      ).toJson(),
      files,
    );
    final gestureId = _gestureId(request);
    await applyAck(
      ack,
      schoolId,
      ackedClientUpdatedAt: PayrollPaymentOutboxHandler.contentOf(
        request,
      ).text('clientUpdatedAt'),
      own: (txn) async {
        await PayrollPaymentOutboxHandler.acknowledgeGesture(txn, gestureId);
        await PayrollPaymentMoneyDao.settle(
          txn,
          PayrollPaymentWriteDao.declarationEntryId(gestureId),
          RecordSyncState.synced,
        );
        await PayrollProofSender.acknowledge(txn, files);
        await txn.update(
          PayrollPaymentWriteDao.table,
          {
            'sync_status': RecordSyncState.synced.dbValue,
            'sync_error': null,
            'sync_error_code': null,
          },
          where: 'id = ?',
          whereArgs: [paymentIdOf(request)],
        );
      },
    );
  }

  @override
  Future<bool> reject(
    PayrollEnvelope request,
    StaffPushFailure failure,
    String schoolId,
  ) async {
    // Une preuve refusée se retire, le paiement reste (§8) : la déclaration
    // repart sans elle.
    if (await _proofs.drop(
      request.body.texts(PayrollPaymentWire.proofIds),
      failure,
    )) {
      return false;
    }
    await refusals.refuseDeclaration(
      paymentIdOf(request),
      _gestureId(request),
      code: failure.storedCode,
      reason: failure.reason,
      details: failure.details,
      nowMs: now(),
    );
    return true;
  }
}

/// `PAYROLL_PAYMENT_PROOF` — une preuve jointe après coup. Son refus ne touche
/// jamais le paiement : elle seule est retirée.
class PayrollPaymentProofHandler extends PayrollPaymentOutboxHandler {
  final PayrollProofSender _proofs;

  PayrollPaymentProofHandler({
    required PayrollProofSender proofs,
    required super.api,
    required super.payments,
    required super.refusals,
    required super.disbursements,
    required super.outbox,
    required super.currentUser,
    required super.extras,
    super.now,
  }) : _proofs = proofs;

  static const String envelopeName = 'proof';

  @override
  String get aggregateType => PayrollOutbox.paymentProof;

  @override
  String get envelope => envelopeName;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kPayrollDeclareAccess;

  @override
  Set<String> get waitsFor => const {PayrollOutbox.paymentDeclaration};

  static String _proofId(PayrollEnvelope request) =>
      request.body.text('id') ?? '';

  @override
  Future<void> send(PayrollEnvelope request, String schoolId) async {
    final files = await _proofs.load([_proofId(request)]);
    // Perdue ou déjà retirée : il n'y a plus rien à joindre.
    if (files.isEmpty) return;
    final ack = await api.addProof(
      extras,
      paymentId: paymentIdOf(request),
      authorId: request.authorId,
      proof: files.single,
    );
    await applyAck(
      ack,
      schoolId,
      own: (txn) => PayrollProofSender.acknowledge(txn, files),
    );
  }

  @override
  Future<bool> reject(
    PayrollEnvelope request,
    StaffPushFailure failure,
    String schoolId,
  ) async {
    await _proofs.refuse(_proofId(request), failure);
    return true;
  }
}
