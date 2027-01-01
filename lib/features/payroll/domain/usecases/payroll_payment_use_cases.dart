import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_checks.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_digest.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';

/// Ce qu'un cas d'usage doit savoir du moment : les données affichées, les
/// droits du compte et le réseau.
class PayrollPaymentContext {
  final PayrollPaymentLedger ledger;
  final PayrollRights rights;
  final bool online;

  const PayrollPaymentContext({
    required this.ledger,
    required this.rights,
    required this.online,
  });

  bool isLocked(String? month) => month == null || ledger.isLocked(month);

  bool hasRefusedMoney(String paymentId) =>
      ledger.snapshot.disbursements.any(
        (d) =>
            d.paymentId == paymentId && d.needsRegularization && !d.isCancelled,
      ) ||
      ledger.book.manualDisbursements.any(
        (m) =>
            m.disbursement.paymentId == paymentId &&
            m.disbursement.needsRegularization &&
            !m.disbursement.isCancelled,
      );

  /// La même porte que celle des boutons.
  PayrollActionGate gate(
    PayrollPaymentAction action,
    PayrollPayment? payment, {
    String? month,
  }) => PayrollPaymentPolicy.gate(
    action,
    payment: payment,
    rights: rights,
    online: online,
    monthLocked: isLocked(month ?? payment?.month),
    hasRefusedMoney: payment != null && hasRefusedMoney(payment.id),
  );

  PayrollPaymentRule? refusal(
    PayrollPaymentAction action,
    PayrollPayment? payment, {
    String? month,
  }) => switch (gate(action, payment, month: month)) {
    PayrollActionGate.allowed => null,
    PayrollActionGate.notApplicable => PayrollPaymentRule.notApplicable,
    PayrollActionGate.forbidden => PayrollPaymentRule.forbidden,
    PayrollActionGate.busy => PayrollPaymentRule.busy,
    PayrollActionGate.offline => PayrollPaymentRule.offline,
  };
}

class LoadPayrollPaymentsUseCase {
  final PayrollPaymentRepository _repository;

  const LoadPayrollPaymentsUseCase(this._repository);

  Future<Either<Failure, PayrollPaymentBook>> call() => _repository.load();
}

/// Enregistre un brouillon. Il peut être incomplet : seuls l'état, le droit et
/// la présence d'agents se jugent ici.
class SavePayrollPaymentDraftUseCase {
  final PayrollPaymentRepository _repository;

  const SavePayrollPaymentDraftUseCase(this._repository);

  Future<Either<Failure, String>> call(
    PayrollPaymentContext context,
    PayrollPaymentDraft draft,
  ) async {
    final id = draft.id;
    final payment = id == null ? null : context.ledger.book.payment(id);
    final rule = context.refusal(PayrollPaymentAction.saveDraft, payment);
    if (rule != null) return PayrollPaymentChecks.left(rule);
    if (draft.lines.isEmpty) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.empty);
    }
    return _repository.saveDraft(draft);
  }
}

/// Pose un geste du circuit ; rend son identifiant.
class RecordPayrollPaymentGestureUseCase {
  final PayrollPaymentRepository _repository;

  const RecordPayrollPaymentGestureUseCase(this._repository);

  static PayrollPaymentAction? actionOf(PayrollPaymentGestureKind kind) =>
      switch (kind) {
        PayrollPaymentGestureKind.submit => PayrollPaymentAction.submit,
        PayrollPaymentGestureKind.withdraw => PayrollPaymentAction.withdraw,
        PayrollPaymentGestureKind.approve => PayrollPaymentAction.approve,
        PayrollPaymentGestureKind.reject => PayrollPaymentAction.reject,
        PayrollPaymentGestureKind.correct => PayrollPaymentAction.correct,
        PayrollPaymentGestureKind.delete => PayrollPaymentAction.delete,
        PayrollPaymentGestureKind.close => PayrollPaymentAction.close,
        PayrollPaymentGestureKind.reviewConform =>
          PayrollPaymentAction.reviewConform,
        PayrollPaymentGestureKind.reviewFlag => PayrollPaymentAction.reviewFlag,
        PayrollPaymentGestureKind.cancelDeclaration =>
          PayrollPaymentAction.cancelDeclaration,
        // Déclarer a son propre cas d'usage.
        PayrollPaymentGestureKind.declare ||
        PayrollPaymentGestureKind.unknown => null,
      };

  Future<Either<Failure, String>> call(
    PayrollPaymentContext context,
    PayrollPayment payment,
    PayrollPaymentGestureKind kind, {
    String? reason,
    String? flagReasonCode,
  }) async {
    final action = actionOf(kind);
    if (action == null) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.notApplicable);
    }
    final rule = context.refusal(action, payment);
    if (rule != null) return PayrollPaymentChecks.left(rule);
    if (kind.needsReason && !PayrollPaymentGestureKind.isReasonValid(reason)) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.reasonRequired);
    }
    if (kind.needsFlagReason) {
      final reasons = context.ledger.snapshot.settings.payments;
      if (!reasons.activeFlagReasons.any((r) => r.code == flagReasonCode)) {
        return PayrollPaymentChecks.left(PayrollPaymentRule.flagReasonRequired);
      }
    }
    final checks = PayrollPaymentChecks(context.ledger);
    if (kind == PayrollPaymentGestureKind.submit) {
      final failure = checks.contentFailure(PayrollPaymentDraft.of(payment));
      if (failure != null) return Left(failure);
    }
    final trimmed = reason?.trim() ?? '';
    return _repository.recordGesture(
      payment.id,
      PayrollGestureInput(
        kind,
        reason: trimmed.isEmpty ? null : trimmed,
        flagReasonCode: kind.needsFlagReason ? flagReasonCode : null,
        linesDigest: kind.carriesDigest
            ? await PayrollPaymentDigest.of(payment)
            : null,
        payrollExpected: kind.carriesDigest
            ? await checks.ledgerFingerprint(payment.month)
            : null,
      ),
    );
  }
}

/// Déclare un paiement autorisé hors de l'application ; rend l'identifiant du
/// geste.
class DeclarePayrollPaymentUseCase {
  final PayrollPaymentRepository _repository;

  const DeclarePayrollPaymentUseCase(this._repository);

  Future<Either<Failure, String>> call(
    PayrollPaymentContext context,
    PayrollPaymentDraft draft,
    PayrollDeclarationInput declaration,
  ) async {
    final id = draft.id;
    final payment = id == null ? null : context.ledger.book.payment(id);
    final rule =
        context.refusal(
          PayrollPaymentAction.declare,
          payment,
          month: draft.month,
        ) ??
        _declarationRule(context, draft, declaration, payment);
    if (rule != null) return PayrollPaymentChecks.left(rule);
    final checks = PayrollPaymentChecks(context.ledger);
    final failure = checks.contentFailure(draft);
    if (failure != null) return Left(failure);
    return _repository.declare(
      draft,
      declaration,
      gesture: PayrollGestureInput(
        PayrollPaymentGestureKind.declare,
        linesDigest: await PayrollPaymentDigest.ofLines(
          draft.lines,
          currency: draft.currency,
        ),
        payrollExpected: await checks.ledgerFingerprint(draft.month),
      ),
      needsReceipt: !context.isLocked(draft.month),
      validationGestureIds: validationsOf(context.ledger, draft.lines),
    );
  }

  static PayrollPaymentRule? _declarationRule(
    PayrollPaymentContext context,
    PayrollPaymentDraft draft,
    PayrollDeclarationInput declaration,
    PayrollPayment? payment,
  ) {
    final settings = context.ledger.snapshot.settings.payments;
    if (!settings.declarationEnabled) {
      return PayrollPaymentRule.declarationDisabled;
    }
    if (!settings.activeApprovalMethods.any(
      (method) => method.code == declaration.approvalMethodCode,
    )) {
      return PayrollPaymentRule.approvalMethodUnknown;
    }
    if ((declaration.note?.trim().length ?? 0) >
        PayrollPaymentDeclaration.maxNoteLength) {
      return PayrollPaymentRule.invalid;
    }
    final limit = settings.declarationLimitOf(draft.currency);
    final amount = draft.lines.fold(0, (sum, line) => sum + line.amountInCents);
    if (limit != null &&
        amount +
                context.ledger.declaredInCents(
                  draft.currency,
                  except: draft.id,
                ) >
            limit) {
      return PayrollPaymentRule.declarationLimitExceeded;
    }
    final paid = declaration.alreadyPaid;
    if (paid != null) {
      for (final line in draft.lines) {
        final payout = paid[line.staffMemberId.toLowerCase()];
        if (payout == null) return PayrollPaymentRule.invalid;
        final rule = PayrollPaymentChecks.payoutRule(payout);
        if (rule != null) return rule;
      }
    }
    return PayrollPaymentChecks.proofsRule(
      declaration.proofs,
      required: settings.declarationProofRequired,
      existing: payment?.proofs.where((proof) => !proof.isRefused).length ?? 0,
    );
  }

  /// La validation en vigueur de chaque mois de paie des lignes.
  static Map<String, String> validationsOf(
    PayrollPaymentLedger ledger,
    Iterable<PayrollPaymentLine> lines,
  ) => {
    for (final line in lines)
      for (final item in line.items)
        if (item.source == PayrollItemSource.payroll)
          if (ledger.snapshot.headers[item.key] case final header?
              when header.status == PayrollStatus.validated)
            item.key: ?header.validationGestureId,
  };
}

/// Verse à un agent tout ou partie de sa ligne : [amounts], un par élément,
/// ou tout le reste.
class DisbursePayrollPaymentUseCase {
  final PayrollPaymentRepository _repository;

  const DisbursePayrollPaymentUseCase(this._repository);

  Future<Either<Failure, Unit>> call(
    PayrollPaymentContext context,
    PayrollPayment payment,
    String staffMemberId,
    PayrollPayout payout, {
    List<int>? amounts,
  }) async {
    final line = payment.line(staffMemberId);
    final rule =
        context.refusal(PayrollPaymentAction.disburse, payment) ??
        (line == null ? PayrollPaymentRule.invalid : null) ??
        PayrollPaymentChecks.payoutRule(payout);
    if (rule != null) return PayrollPaymentChecks.left(rule);
    final ledger = context.ledger;
    final items = <PayrollPaymentItem>[];
    final paid = <int>[];
    for (final (index, item) in line!.items.indexed) {
      final remaining = ledger.remainingOf(item, staffMemberId);
      final amount = amounts == null ? remaining : amounts[index];
      if (amount < 0) {
        return PayrollPaymentChecks.left(PayrollPaymentRule.invalid);
      }
      if (amount > remaining) {
        return PayrollPaymentChecks.left(PayrollPaymentRule.exceedsBalance);
      }
      if (amount == 0) continue;
      items.add(item);
      paid.add(amount);
    }
    if (items.isEmpty) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.empty);
    }
    final validations = DeclarePayrollPaymentUseCase.validationsOf(ledger, [
      line.withItems(items),
    ]);
    if (items.any(
      (item) =>
          item.source == PayrollItemSource.payroll &&
          validations[item.key] == null,
    )) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.notValidated);
    }
    return _repository.disburse(
      PayrollPaymentPayoutDraft(
        paymentId: payment.id,
        staffMemberId: line.staffMemberId,
        items: items,
        amounts: paid,
        payout: payout,
        validationGestureIds: validations,
      ),
    );
  }
}

/// Rattache des versements refusés d'un agent à un paiement en vigueur, sous
/// les mêmes identifiants (§8).
class ReattachPayrollDisbursementsUseCase {
  final PayrollPaymentRepository _repository;

  const ReattachPayrollDisbursementsUseCase(this._repository);

  Future<Either<Failure, Unit>> call(
    PayrollPaymentContext context,
    PayrollPayment payment,
    Set<String> disbursementIds,
  ) async {
    if (!context.rights.canWrite) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.forbidden);
    }
    if (!payment.status.isInForce) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.notApplicable);
    }
    return _repository.reattach(
      disbursementIds,
      paymentId: payment.id,
      validationGestureIds: DeclarePayrollPaymentUseCase.validationsOf(
        context.ledger,
        payment.lines,
      ),
    );
  }
}

class AddPayrollPaymentProofUseCase {
  final PayrollPaymentRepository _repository;

  const AddPayrollPaymentProofUseCase(this._repository);

  Future<Either<Failure, Unit>> call(
    PayrollPaymentContext context,
    PayrollPayment payment,
    CapturedDocument document,
  ) async {
    final rule =
        context.refusal(PayrollPaymentAction.addProof, payment) ??
        PayrollPaymentChecks.proofsRule(
          [document],
          required: true,
          existing: payment.proofs.where((proof) => !proof.isRefused).length,
        );
    if (rule != null) return PayrollPaymentChecks.left(rule);
    return _repository.addProof(payment.id, document);
  }
}

class OpenPayrollPaymentProofUseCase {
  final PayrollPaymentRepository _repository;

  const OpenPayrollPaymentProofUseCase(this._repository);

  Future<Either<Failure, Uint8List>> call(
    PayrollPayment payment,
    PayrollPaymentProof proof,
  ) => _repository.proofBytes(payment.id, proof);
}

/// Annule le versement d'un arriéré créé à la main, ou retire un versement
/// refusé dont l'argent n'est pas sorti : le motif est obligatoire.
class CancelManualArrearDisbursementUseCase {
  final PayrollPaymentRepository _repository;

  const CancelManualArrearDisbursementUseCase(this._repository);

  Future<Either<Failure, Unit>> call(
    ManualArrearDisbursement disbursement,
    String reason,
  ) async {
    if (reason.trim().isEmpty) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.reasonRequired);
    }
    if (disbursement.disbursement.isCancelled) return const Right(unit);
    return _repository.cancelManualDisbursement(disbursement, reason.trim());
  }
}
