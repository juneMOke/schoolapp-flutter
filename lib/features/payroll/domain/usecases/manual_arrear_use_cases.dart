import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_checks.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';

/// Ce que l'on peut faire d'un arriéré créé à la main (contrat Paie v2, §5) :
/// la même lecture « état, droit, réseau » que les paiements.
abstract final class ManualArrearPolicy {
  static PayrollActionGate gate(
    PayrollPaymentGestureKind kind,
    ManualArrear arrear, {
    required PayrollRights rights,
    required bool online,
    required bool inUse,
  }) {
    final status = arrear.status;
    final live =
        status == ManualArrearStatus.approved ||
        status == ManualArrearStatus.settled;
    final review = arrear.reviewStatus;
    final reviewable =
        arrear.isDeclaration &&
        live &&
        (review == PayrollReviewStatus.toReview ||
            review == PayrollReviewStatus.flagged);
    final (applies, permitted) = switch (kind) {
      PayrollPaymentGestureKind.approve || PayrollPaymentGestureKind.reject => (
        status == ManualArrearStatus.submitted,
        rights.canManage,
      ),
      PayrollPaymentGestureKind.withdraw => (
        status == ManualArrearStatus.submitted,
        rights.canWrite,
      ),
      PayrollPaymentGestureKind.reviewConform ||
      PayrollPaymentGestureKind.reviewFlag => (reviewable, rights.canManage),
      PayrollPaymentGestureKind.cancelDeclaration => (
        reviewable && review == PayrollReviewStatus.flagged && !inUse,
        rights.canDeclare,
      ),
      _ => (false, false),
    };
    if (arrear.isDeleted || !applies) return PayrollActionGate.notApplicable;
    if (!permitted) return PayrollActionGate.forbidden;
    if (arrear.syncState == RecordSyncState.pending ||
        arrear.pendingGesture != null) {
      return PayrollActionGate.busy;
    }
    return online ? PayrollActionGate.allowed : PayrollActionGate.offline;
  }
}

/// Soumet un arriéré, ou le soumet de nouveau après un refus ; le déclare si
/// [declaration] est donnée. Rend l'identifiant de l'arriéré, ou du geste de
/// déclaration.
class SendManualArrearUseCase {
  final ManualArrearRepository _repository;
  final DateTime Function() _now;

  const SendManualArrearUseCase(
    this._repository, {
    DateTime Function() now = DateTime.now,
  }) : _now = now;

  Future<Either<Failure, String>> call(
    PayrollPaymentContext context,
    ManualArrearDraft draft, {
    PayrollDeclarationInput? declaration,
  }) async {
    final rule = _rule(context, draft, declaration);
    if (rule != null) return PayrollPaymentChecks.left(rule);
    return declaration == null
        ? _repository.submit(draft)
        : _repository.declare(draft, declaration);
  }

  PayrollPaymentRule? _rule(
    PayrollPaymentContext context,
    ManualArrearDraft draft,
    PayrollDeclarationInput? declaration,
  ) {
    final rights = context.rights;
    if (declaration == null ? !rights.canWrite : !rights.canDeclare) {
      return PayrollPaymentRule.forbidden;
    }
    final id = draft.id;
    final existing = id == null ? null : context.ledger.book.manualArrear(id);
    // Soumis, il ne se réécrit plus : on le retire d'abord.
    if (existing != null &&
        existing.status != null &&
        existing.status != ManualArrearStatus.rejected &&
        existing.status != ManualArrearStatus.withdrawn) {
      return PayrollPaymentRule.notApplicable;
    }
    final settings = context.ledger.snapshot.settings.payments;
    final current = PayrollMonth.of(_now());
    final age = PayrollMonth.between(draft.originMonth, current);
    if (!settings.manualArrearNatures.contains(draft.nature) ||
        PayrollMonth.parse(draft.originMonth) == null ||
        age < 0 ||
        age > settings.manualArrearMaxMonths ||
        draft.amountPerStaffInCents <= 0) {
      return PayrollPaymentRule.invalid;
    }
    if (draft.staffMemberIds.isEmpty) return PayrollPaymentRule.empty;
    if (draft.nature == ManualArrearNature.other &&
        !PayrollPaymentGestureKind.isReasonValid(draft.reason)) {
      return PayrollPaymentRule.reasonRequired;
    }
    if (declaration != null) {
      if (!settings.declarationEnabled) {
        return PayrollPaymentRule.declarationDisabled;
      }
      if (!settings.activeApprovalMethods.any(
        (method) => method.code == declaration.approvalMethodCode,
      )) {
        return PayrollPaymentRule.approvalMethodUnknown;
      }
      final limit = settings.manualArrearLimitOf(draft.currency);
      final total = draft.amountPerStaffInCents * draft.staffMemberIds.length;
      if (limit != null &&
          total +
                  context.ledger.declaredArrearsInCents(
                    draft.currency,
                    except: id,
                  ) >
              limit) {
        return PayrollPaymentRule.declarationLimitExceeded;
      }
    }
    return PayrollPaymentChecks.proofsRule(
      [...draft.proofs, ...?declaration?.proofs],
      required:
          settings.openingBalanceProofRequired &&
              draft.nature == ManualArrearNature.openingBalance ||
          declaration != null && settings.declarationProofRequired,
      existing: existing?.proofs.where((proof) => !proof.isRefused).length ?? 0,
    );
  }
}

class RecordManualArrearGestureUseCase {
  final ManualArrearRepository _repository;

  const RecordManualArrearGestureUseCase(this._repository);

  Future<Either<Failure, String>> call(
    PayrollPaymentContext context,
    ManualArrear arrear,
    PayrollPaymentGestureKind kind, {
    String? reason,
    String? flagReasonCode,
  }) async {
    final inUse = context.ledger.isInUse(arrear);
    if (kind == PayrollPaymentGestureKind.cancelDeclaration && inUse) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.arrearInUse);
    }
    final gate = ManualArrearPolicy.gate(
      kind,
      arrear,
      rights: context.rights,
      online: context.online,
      inUse: inUse,
    );
    final rule = switch (gate) {
      PayrollActionGate.allowed => null,
      PayrollActionGate.notApplicable => PayrollPaymentRule.notApplicable,
      PayrollActionGate.forbidden => PayrollPaymentRule.forbidden,
      PayrollActionGate.busy => PayrollPaymentRule.busy,
      PayrollActionGate.offline => PayrollPaymentRule.offline,
    };
    if (rule != null) return PayrollPaymentChecks.left(rule);
    if (kind.needsReason && !PayrollPaymentGestureKind.isReasonValid(reason)) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.reasonRequired);
    }
    final payments = context.ledger.snapshot.settings.payments;
    if (kind.needsFlagReason &&
        !payments.activeFlagReasons.any((r) => r.code == flagReasonCode)) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.flagReasonRequired);
    }
    final trimmed = reason?.trim() ?? '';
    return _repository.recordGesture(
      arrear.id,
      PayrollGestureInput(
        kind,
        reason: trimmed.isEmpty ? null : trimmed,
        flagReasonCode: kind.needsFlagReason ? flagReasonCode : null,
        expectedClientUpdatedAt: kind == PayrollPaymentGestureKind.approve
            ? arrear.clientUpdatedAt
            : null,
      ),
    );
  }
}

/// Joint une preuve à un arriéré : soumis ou refusé, ou déclaré tant que la
/// direction ne l'a pas jugé conforme (contrat §5).
class AddManualArrearProofUseCase {
  final ManualArrearRepository _repository;

  const AddManualArrearProofUseCase(this._repository);

  static PayrollActionGate gate(ManualArrear arrear, PayrollRights rights) {
    final open = switch (arrear.status) {
      ManualArrearStatus.submitted || ManualArrearStatus.rejected => true,
      ManualArrearStatus.approved =>
        arrear.isDeclaration &&
            arrear.reviewStatus != PayrollReviewStatus.conform,
      _ => false,
    };
    if (arrear.isDeleted || !open) return PayrollActionGate.notApplicable;
    return rights.canWrite
        ? PayrollActionGate.allowed
        : PayrollActionGate.forbidden;
  }

  Future<Either<Failure, Unit>> call(
    PayrollPaymentContext context,
    ManualArrear arrear,
    CapturedDocument document,
  ) async {
    final rule = switch (gate(arrear, context.rights)) {
      PayrollActionGate.allowed => PayrollPaymentChecks.proofsRule(
        [document],
        required: true,
        existing: arrear.proofs.where((proof) => !proof.isRefused).length,
      ),
      PayrollActionGate.forbidden => PayrollPaymentRule.forbidden,
      _ => PayrollPaymentRule.notApplicable,
    };
    if (rule != null) return PayrollPaymentChecks.left(rule);
    return _repository.addProof(arrear.id, document);
  }
}

class OpenManualArrearProofUseCase {
  final ManualArrearRepository _repository;

  const OpenManualArrearProofUseCase(this._repository);

  Future<Either<Failure, Uint8List>> call(
    ManualArrear arrear,
    PayrollPaymentProof proof,
  ) => _repository.proofBytes(arrear.id, proof);
}

/// Enregistre les réglages en ligne, sur la version vue (§6).
class SavePayrollSettingsOnlineUseCase {
  final PayrollOnlineSettingsRepository _repository;

  const SavePayrollSettingsOnlineUseCase(this._repository);

  Future<Either<Failure, PayrollSettings>> call(
    PayrollSettings settings, {
    required bool online,
  }) async {
    if (!online) return PayrollPaymentChecks.left(PayrollPaymentRule.offline);
    // Un enregistrement d'avant attend dans la file : il passerait par-dessus.
    if (settings.syncState == RecordSyncState.pending) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.busy);
    }
    if (settings.payments.isServed && settings.payments.invalidField != null) {
      return PayrollPaymentChecks.left(PayrollPaymentRule.invalid);
    }
    return _repository.save(settings);
  }
}
