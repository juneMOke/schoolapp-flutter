import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/payments/manual_arrear_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/manual_arrear_outbox_handlers.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_api.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_request_factory.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_wire.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_proof_blobs.dart';
import 'package:school_app_flutter/features/payroll/data/repositories/payroll_payment_repository_impl.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_local_writer.dart';

class ManualArrearRepositoryImpl implements ManualArrearRepository {
  final ManualArrearDao _arrears;
  final StaffLocalWriter _writer;
  final PayrollProofBlobs _blobs;
  final PayrollPaymentApi _api;
  final Map<String, dynamic> _extras;
  final IdGenerator _ids;
  final DateTime Function() _now;

  const ManualArrearRepositoryImpl({
    required ManualArrearDao arrears,
    required StaffLocalWriter writer,
    required PayrollProofBlobs blobs,
    required PayrollPaymentApi api,
    required Map<String, dynamic> extras,
    required IdGenerator ids,
    DateTime Function() now = DateTime.now,
  }) : _arrears = arrears,
       _writer = writer,
       _blobs = blobs,
       _api = api,
       _extras = extras,
       _ids = ids,
       _now = now;

  Future<Either<Failure, String>> _write(
    String what,
    Future<String> Function(PayrollPaymentRequestFactory requests, int nowMs)
    write,
  ) async {
    final session = _writer.session();
    if (session == null) return const Left(StaffLocalWriter.noSession);
    final now = _now();
    var id = '';
    final written = await _writer.run(what, () async {
      id = await write(
        PayrollPaymentRequestFactory(
          authorId: session.authorId,
          schoolId: session.schoolId,
          stamp: now.toUtc().toIso8601String(),
          ids: _ids,
        ),
        now.millisecondsSinceEpoch,
      );
    });
    return written.map((_) => id);
  }

  @override
  Future<Either<Failure, String>> submit(ManualArrearDraft draft) => _write(
    "Écriture de l'arriéré",
    (requests, nowMs) async => (await _send(draft, null, requests, nowMs)).$1,
  );

  @override
  Future<Either<Failure, String>> declare(
    ManualArrearDraft draft,
    PayrollDeclarationInput declaration,
  ) => _write(
    "Déclaration de l'arriéré",
    (requests, nowMs) async =>
        (await _send(draft, declaration, requests, nowMs)).$2!,
  );

  /// L'identifiant de l'arriéré, et celui du geste s'il est déclaré.
  Future<(String, String?)> _send(
    ManualArrearDraft draft,
    PayrollDeclarationInput? declaration,
    PayrollPaymentRequestFactory requests,
    int nowMs,
  ) async {
    final id = draft.id ?? requests.newId();
    final known = draft.id == null
        ? null
        : await _arrears.find(id, schoolId: requests.schoolId);
    final gesture = declaration == null
        ? null
        : requests.gesture(
            const PayrollGestureInput(PayrollPaymentGestureKind.declare),
            // Dû, donc payable, seulement une fois accusé.
            needsReceipt: true,
          );
    final proofs = await PayrollPaymentRepositoryImpl.sealProofs(_blobs, [
      ...draft.proofs,
      ...?declaration?.proofs,
    ], requests);
    final arrear = ManualArrear(
      id: id,
      nature: draft.nature,
      originMonth: draft.originMonth,
      currency: draft.currency,
      amountPerStaffInCents: draft.amountPerStaffInCents,
      staffMemberIds: draft.staffMemberIds,
      reason: PayrollPaymentRequestFactory.blankToNull(draft.reason),
      circuit: declaration == null
          ? PayrollCircuitKind.validation
          : PayrollCircuitKind.declaration,
      clientUpdatedAt: requests.stamp,
    );
    await _arrears.send(
      arrear,
      PayrollEnvelope(
        name: PayrollPaymentWire.manualArrear,
        authorId: requests.authorId,
        body: {
          'id': id,
          'nature': arrear.nature.wire,
          'originMonth': arrear.originMonth,
          'currency': arrear.currency,
          'amountPerStaffInCents': arrear.amountPerStaffInCents,
          'staffMemberIds': arrear.staffMemberIds,
          'reason': arrear.reason,
          'clientUpdatedAt': arrear.clientUpdatedAt,
          if (declaration != null) ...{
            'gestureId': gesture!.id,
            'approvalMethodCode': declaration.approvalMethodCode,
            'note': PayrollPaymentRequestFactory.blankToNull(declaration.note),
          },
          PayrollPaymentWire.proofIds: [
            for (final proof in known?.proofs ?? const <PayrollPaymentProof>[])
              if (proof.syncState == RecordSyncState.pending) proof.id,
            for (final proof in proofs) proof.id,
          ],
        },
      ),
      newProofs: proofs,
      declaration: gesture,
      schoolId: requests.schoolId,
      nowMs: nowMs,
    );
    return (id, gesture?.id);
  }

  @override
  Future<Either<Failure, String>> recordGesture(
    String arrearId,
    PayrollGestureInput input,
  ) => _write('Écriture du geste', (requests, nowMs) async {
    final gesture = requests.gesture(input);
    await _arrears.addGesture(
      arrearId,
      gesture,
      requests.gestureRequest(
        gesture,
        input,
        ownerField: ManualArrearGestureHandler.ownerField,
        ownerId: arrearId,
      ),
      schoolId: requests.schoolId,
      nowMs: nowMs,
    );
    return gesture.id;
  });

  @override
  Future<Either<Failure, Unit>> addProof(
    String arrearId,
    CapturedDocument document,
  ) async {
    final written = await _write('Écriture de la preuve', (
      requests,
      nowMs,
    ) async {
      final proof = (await PayrollPaymentRepositoryImpl.sealProofs(_blobs, [
        document,
      ], requests)).single;
      await _arrears.addProof(
        arrearId,
        proof,
        PayrollEnvelope(
          name: ManualArrearProofHandler.envelopeName,
          body: {
            'id': proof.id,
            ManualArrearGestureHandler.ownerField: arrearId,
          },
          authorId: requests.authorId,
        ),
        schoolId: requests.schoolId,
        nowMs: nowMs,
      );
      return proof.id;
    });
    return written.map((_) => unit);
  }

  @override
  Future<Either<Failure, Uint8List>> proofBytes(
    String arrearId,
    PayrollPaymentProof proof,
  ) => PayrollPaymentRepositoryImpl.readProof(
    _blobs,
    proof,
    () => _api.downloadManualArrearProof(
      _extras,
      arrearId: arrearId,
      proofId: proof.id,
    ),
  );
}
