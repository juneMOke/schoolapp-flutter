import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_documents.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/manual_arrear_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_money_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payment_outcome.dart';

/// Les gestes sur un paiement, avec l'attente de l'accusé quand le contrat la
/// demande (§1.3, « Réseau oui »). Partagés par RH · Paie et par les Dépenses :
/// un seul paiement, deux portes.
class PayrollPaymentCommands {
  final SavePayrollPaymentDraftUseCase _save;
  final RecordPayrollPaymentGestureUseCase _gesture;
  final DeclarePayrollPaymentUseCase _declare;
  final DisbursePayrollPaymentUseCase _disburse;
  final ReattachPayrollDisbursementsUseCase _reattach;
  final AddPayrollPaymentProofUseCase _addProof;
  final OpenPayrollPaymentProofUseCase _openProof;
  final CancelManualArrearDisbursementUseCase _cancelManual;
  final CancelPayrollDisbursementUseCase _cancel;
  final SendManualArrearUseCase _sendArrear;
  final PayrollReceipts _receipts;
  final PayrollPaymentDocuments _documents;

  const PayrollPaymentCommands({
    required SavePayrollPaymentDraftUseCase save,
    required RecordPayrollPaymentGestureUseCase gesture,
    required DeclarePayrollPaymentUseCase declare,
    required DisbursePayrollPaymentUseCase disburse,
    required ReattachPayrollDisbursementsUseCase reattach,
    required AddPayrollPaymentProofUseCase addProof,
    required OpenPayrollPaymentProofUseCase openProof,
    required CancelManualArrearDisbursementUseCase cancelManual,
    required CancelPayrollDisbursementUseCase cancel,
    required SendManualArrearUseCase sendArrear,
    required PayrollReceipts receipts,
    required PayrollPaymentDocuments documents,
  }) : _save = save,
       _gesture = gesture,
       _declare = declare,
       _disburse = disburse,
       _reattach = reattach,
       _addProof = addProof,
       _openProof = openProof,
       _cancelManual = cancelManual,
       _cancel = cancel,
       _sendArrear = sendArrear,
       _receipts = receipts,
       _documents = documents;

  /// Rend l'identifiant du brouillon.
  Future<PayrollPaymentOutcome> saveDraft(
    PayrollPaymentContext context,
    PayrollPaymentDraft draft,
  ) async => (await _save(
    context,
    draft,
  )).fold(PayrollPaymentOutcome.of, PayrollPaymentOutcome.done);

  Future<PayrollPaymentOutcome> gesture(
    PayrollPaymentContext context,
    PayrollPayment payment,
    PayrollPaymentGestureKind kind, {
    String? reason,
    String? flagReasonCode,
  }) async {
    final result = await _gesture(
      context,
      payment,
      kind,
      reason: reason,
      flagReasonCode: flagReasonCode,
    );
    return result.fold(
      (failure) async => PayrollPaymentOutcome.of(failure),
      (id) => kind.needsReceipt
          ? _await(id)
          : Future.value(PayrollPaymentOutcome.done(id)),
    );
  }

  /// Déclare ; l'accusé ne s'attend que si le mois se verrouille par là.
  Future<PayrollPaymentOutcome> declare(
    PayrollPaymentContext context,
    PayrollPaymentDraft draft,
    PayrollDeclarationInput declaration,
  ) async {
    final waits = !context.isLocked(draft.month);
    final result = await _declare(context, draft, declaration);
    return result.fold(
      (failure) async => PayrollPaymentOutcome.of(failure),
      (id) => waits ? _await(id) : Future.value(PayrollPaymentOutcome.done(id)),
    );
  }

  Future<PayrollPaymentOutcome> _await(String gestureId) async =>
      switch (await _receipts.ofGesture(gestureId)) {
        PayrollReceipt.accepted => PayrollPaymentOutcome.done(gestureId),
        PayrollReceipt.refused => PayrollPaymentOutcome(
          PayrollOutcomeKind.refused,
          id: gestureId,
        ),
        PayrollReceipt.sending => PayrollPaymentOutcome.sending(gestureId),
      };

  Future<PayrollPaymentOutcome> disburse(
    PayrollPaymentContext context,
    PayrollPayment payment,
    String staffMemberId,
    PayrollPayout payout,
  ) async => _unit(await _disburse(context, payment, staffMemberId, payout));

  Future<PayrollPaymentOutcome> reattach(
    PayrollPaymentContext context,
    PayrollPayment payment,
    Set<String> disbursementIds,
  ) async => _unit(await _reattach(context, payment, disbursementIds));

  Future<PayrollPaymentOutcome> addProof(
    PayrollPaymentContext context,
    PayrollPayment payment,
    CapturedDocument document,
  ) async => _unit(await _addProof(context, payment, document));

  Future<Either<Failure, Uint8List>> proof(
    PayrollPayment payment,
    PayrollPaymentProof proof,
  ) => _openProof(payment, proof);

  /// Annule un versement, ou retire un versement refusé dont l'argent n'est
  /// pas sorti.
  Future<PayrollPaymentOutcome> cancelDisbursement(
    PayrollDisbursement disbursement,
    String reason, {
    ManualArrearDisbursement? manual,
  }) async => _unit(
    manual == null
        ? await _cancel(disbursement, reason)
        : await _cancelManual(manual, reason),
  );

  /// Crée un arriéré. Une déclaration s'accuse ; une soumission part seule.
  Future<PayrollPaymentOutcome> sendArrear(
    PayrollPaymentContext context,
    ManualArrearDraft draft, {
    PayrollDeclarationInput? declaration,
  }) async => (await _sendArrear(
    context,
    draft,
    declaration: declaration,
  )).fold(PayrollPaymentOutcome.of, PayrollPaymentOutcome.done);

  Future<Either<Failure, Uint8List>> signatureSheet(String paymentId) =>
      _documents.signatureSheet(paymentId);

  static PayrollPaymentOutcome _unit(Either<Failure, Unit> result) =>
      result.fold(
        PayrollPaymentOutcome.of,
        (_) => const PayrollPaymentOutcome.done(),
      );
}
