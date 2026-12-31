import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/capture/document_type_sniffer.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_read.dart';
import 'package:school_app_flutter/features/payroll/data/payments/manual_arrear_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_api.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_declaration_handler.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_guard.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_money_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_request_factory.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_wire.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_write_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_proof_blobs.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_cancellation_dto.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_local_writer.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les tables des paiements, réunies.
class PayrollPaymentLocal {
  final PayrollPaymentDao payments;
  final PayrollPaymentWriteDao writes;
  final PayrollPaymentMoneyDao money;
  final ManualArrearDao arrears;

  PayrollPaymentLocal(DatabaseExecutor db)
    : payments = PayrollPaymentDao(db),
      writes = PayrollPaymentWriteDao(db),
      money = PayrollPaymentMoneyDao(db),
      arrears = ManualArrearDao(db);
}

class PayrollPaymentRepositoryImpl implements PayrollPaymentRepository {
  final PayrollPaymentLocal _local;
  final StaffLocalWriter _writer;
  final PayrollProofBlobs _blobs;
  final PayrollPaymentApi _api;
  final Map<String, dynamic> _extras;
  final IdGenerator _ids;
  final DateTime Function() _now;

  const PayrollPaymentRepositoryImpl({
    required PayrollPaymentLocal local,
    required StaffLocalWriter writer,
    required PayrollProofBlobs blobs,
    required PayrollPaymentApi api,
    required Map<String, dynamic> extras,
    required IdGenerator ids,
    DateTime Function() now = DateTime.now,
  }) : _local = local,
       _writer = writer,
       _blobs = blobs,
       _api = api,
       _extras = extras,
       _ids = ids,
       _now = now;

  @override
  Future<Either<Failure, PayrollPaymentBook>> load() async {
    final session = _writer.session();
    if (session == null) return const Right(PayrollPaymentBook.empty);
    try {
      return Right(
        PayrollPaymentBook(
          payments: [
            for (final payment in await _local.payments.forSchool(
              session.schoolId,
            ))
              if (!payment.isDeleted) payment,
          ],
          manualArrears: [
            for (final arrear in await _local.arrears.forSchool(
              session.schoolId,
            ))
              if (!arrear.isDeleted) arrear,
          ],
          manualDisbursements: await _local.money.manualForSchool(
            session.schoolId,
          ),
        ),
      );
    } catch (e) {
      return Left(StorageFailure('Lecture des paiements : $e'));
    }
  }

  /// Une écriture : la session, l'horloge, puis [write], qui rend un résultat
  /// ou lève un [PayrollPaymentRuleFailure].
  Future<Either<Failure, T>> _write<T>(
    String what,
    Future<T> Function(PayrollPaymentRequestFactory requests, int nowMs) write,
  ) async {
    final session = _writer.session();
    if (session == null) return const Left(StaffLocalWriter.noSession);
    final now = _now();
    final requests = PayrollPaymentRequestFactory(
      authorId: session.authorId,
      schoolId: session.schoolId,
      stamp: now.toUtc().toIso8601String(),
      ids: _ids,
    );
    late T result;
    PayrollPaymentRuleFailure? refused;
    final written = await _writer.run(what, () async {
      try {
        result = await write(requests, now.millisecondsSinceEpoch);
      } on _Refused catch (e) {
        refused = e.failure;
      }
    });
    if (refused case final failure?) return Left(failure);
    return written.map((_) => result);
  }

  @override
  Future<Either<Failure, String>> saveDraft(PayrollPaymentDraft draft) =>
      _write('Écriture du brouillon', (requests, nowMs) async {
        final payment = requests.payment(draft);
        await _local.writes.saveDraft(
          payment,
          authorId: requests.authorId,
          schoolId: requests.schoolId,
          nowMs: nowMs,
        );
        return payment.id;
      });

  @override
  Future<Either<Failure, String>> recordGesture(
    String paymentId,
    PayrollGestureInput input,
  ) => _write('Écriture du geste', (requests, nowMs) async {
    final gesture = requests.gesture(input);
    await _local.writes.addGesture(
      paymentId,
      gesture,
      requests.gestureRequest(
        gesture,
        input,
        ownerField: 'paymentId',
        ownerId: paymentId,
      ),
      schoolId: requests.schoolId,
      nowMs: nowMs,
    );
    return gesture.id;
  });

  @override
  Future<Either<Failure, String>> declare(
    PayrollPaymentDraft draft,
    PayrollDeclarationInput declaration, {
    required PayrollGestureInput gesture,
    required bool needsReceipt,
    required Map<String, String> validationGestureIds,
  }) => _write('Écriture de la déclaration', (requests, nowMs) async {
    final posed = requests.gesture(gesture, needsReceipt: needsReceipt);
    final payment = requests.payment(draft, declaration: declaration);
    final refused = await _local.money.refusedOn(payment.id);
    final parts = requests.declaredMoney(
      payment,
      declaration,
      gestureId: posed.id,
      validations: validationGestureIds,
      refused: refused,
    );
    if (parts == null) throw _Refused(PayrollPaymentRule.refusedMoney);
    final known = await _local.payments.find(
      payment.id,
      schoolId: requests.schoolId,
    );
    final proofs = await _seal(declaration.proofs, requests);
    await _local.writes.declare(
      payment,
      posed,
      requests.declarationRequest(
        payment,
        posed,
        gesture,
        parts: parts,
        proofIds: [
          // Celles d'une déclaration refusée repartent avec la nouvelle.
          for (final proof in known?.proofs ?? const <PayrollPaymentProof>[])
            if (proof.syncState == RecordSyncState.pending) proof.id,
          for (final proof in proofs) proof.id,
        ],
      ),
      newProofs: proofs,
      parts: parts,
      schoolId: requests.schoolId,
      nowMs: nowMs,
    );
    return posed.id;
  });

  /// Les octets **avant** la transaction : un envoi sans eux ne partirait
  /// jamais. Si l'écriture échoue ensuite, il reste un fichier de trop.
  Future<List<PayrollPaymentProof>> _seal(
    List<CapturedDocument> documents,
    PayrollPaymentRequestFactory requests,
  ) => sealProofs(_blobs, documents, requests);

  static Future<List<PayrollPaymentProof>> sealProofs(
    PayrollProofBlobs blobs,
    List<CapturedDocument> documents,
    PayrollPaymentRequestFactory requests,
  ) async {
    final proofs = <PayrollPaymentProof>[];
    for (final document in documents) {
      final proof = PayrollPaymentProof(
        id: requests.newId(),
        fileName: document.fileName,
        contentType:
            (DocumentTypeSniffer.sniff(document.bytes) ?? document.mimeType)
                .value,
        sizeBytes: document.bytes.length,
        addedAt: requests.stamp,
        syncState: RecordSyncState.pending,
      );
      if (!await blobs.write(proof.id, document.bytes)) {
        throw StateError('Preuve non scellée');
      }
      proofs.add(proof);
    }
    return proofs;
  }

  @override
  Future<Either<Failure, Unit>> addProof(
    String paymentId,
    CapturedDocument document,
  ) => _write('Écriture de la preuve', (requests, nowMs) async {
    final proof = (await _seal([document], requests)).single;
    await _local.writes.addProof(
      paymentId,
      proof,
      PayrollEnvelope(
        name: PayrollPaymentProofHandler.envelopeName,
        body: {'id': proof.id, 'paymentId': paymentId},
        authorId: requests.authorId,
      ).toJson(),
      schoolId: requests.schoolId,
      nowMs: nowMs,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Uint8List>> proofBytes(
    String paymentId,
    PayrollPaymentProof proof,
  ) => readProof(
    _blobs,
    proof.id,
    () => _api.downloadProof(_extras, paymentId: paymentId, proofId: proof.id),
  );

  /// Les octets de la tablette, sinon ceux du serveur ; un arriéré créé à la
  /// main lit les siens pareil.
  static Future<Either<Failure, Uint8List>> readProof(
    PayrollProofBlobs blobs,
    String proofId,
    Future<Uint8List> Function() download,
  ) async {
    try {
      final read = await blobs.read(proofId);
      if (read is BlobFound) return Right(read.blob.bytes);
      final bytes = await download();
      // Gardée pour la relire sans réseau ; un échec ne coûte rien.
      await blobs.write(proofId, bytes);
      return Right(bytes);
    } on DioException catch (e) {
      return Left(ApiErrorParser.failureOf(e));
    } catch (e) {
      return Left(StorageFailure('Preuve illisible : $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> disburse(PayrollPaymentPayoutDraft draft) =>
      _write('Écriture du versement', (requests, nowMs) async {
        final parts = requests.money(
          paymentId: draft.paymentId,
          staffMemberId: draft.staffMemberId,
          items: draft.items,
          amounts: draft.amounts,
          currency: await _currencyOf(draft.paymentId, requests.schoolId),
          payout: draft.payout,
          validations: draft.validationGestureIds,
        );
        await _pay(draft.paymentId, parts, requests, nowMs);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> reattach(
    Set<String> disbursementIds, {
    required String paymentId,
    required Map<String, String> validationGestureIds,
  }) => _write('Régularisation du versement', (requests, nowMs) async {
    final refused = await _local.money.byIds(disbursementIds);
    final parts = [
      for (final part in refused)
        if (part.disbursement.needsRegularization &&
            !part.disbursement.isCancelled)
          requests.underPayment(part, paymentId, validationGestureIds),
    ];
    final agents = {
      for (final part in parts) part.disbursement.staffMemberId.toLowerCase(),
    };
    if (parts.length != disbursementIds.length ||
        agents.length != 1 ||
        parts.any(
          (p) => !p.isManual && !validationGestureIds.containsKey(p.key),
        )) {
      throw _Refused(PayrollPaymentRule.notApplicable);
    }
    await _pay(paymentId, parts, requests, nowMs);
    return unit;
  });

  Future<void> _pay(
    String paymentId,
    List<PayrollMoneyPart> parts,
    PayrollPaymentRequestFactory requests,
    int nowMs,
  ) async {
    final groupId = requests.newId();
    final written = await _local.writes.disburse(
      paymentId,
      parts,
      requests.disbursementRequest(
        paymentId,
        parts,
        entryId: PayrollPaymentWriteDao.disbursementEntryId(groupId),
      ),
      groupId: groupId,
      schoolId: requests.schoolId,
      nowMs: nowMs,
      guard: (txn) => PayrollPaymentGuard.fits(txn, paymentId, parts),
    );
    if (!written) throw _Refused(PayrollPaymentRule.exceedsBalance);
  }

  Future<String> _currencyOf(String paymentId, String schoolId) async {
    final payment = await _local.payments.find(paymentId, schoolId: schoolId);
    if (payment == null) throw _Refused(PayrollPaymentRule.notApplicable);
    return payment.currency;
  }

  @override
  Future<Either<Failure, Unit>> cancelManualDisbursement(
    ManualArrearDisbursement disbursement,
    String reason,
  ) => _write('Annulation du versement', (requests, nowMs) async {
    await _local.money.cancelManual(
      PayrollCancellationRequestDto(
        cancellationId: requests.newId(),
        targetId: disbursement.disbursement.id,
        reason: reason,
        clientRecordedAt: requests.stamp,
        authorId: requests.authorId,
      ),
      target: disbursement,
      schoolId: requests.schoolId,
      nowMs: nowMs,
    );
    return unit;
  });
}

class _Refused implements Exception {
  final PayrollPaymentRuleFailure failure;

  _Refused(PayrollPaymentRule rule) : failure = PayrollPaymentRuleFailure(rule);
}
