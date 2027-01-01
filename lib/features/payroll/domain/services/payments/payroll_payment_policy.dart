import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';

/// Ce que l'on peut vouloir faire d'un paiement (contrat Paie v2, §1.3).
enum PayrollPaymentAction {
  saveDraft,
  submit,
  withdraw,
  approve,
  reject,
  correct,
  delete,
  declare,
  disburse,
  close,
  reviewConform,
  reviewFlag,
  cancelDeclaration,
  addProof,
  read,
}

/// Les quatre droits de la Paie.
class PayrollRights {
  final bool canRead;
  final bool canWrite;
  final bool canManage;
  final bool canDeclare;

  const PayrollRights({
    this.canRead = false,
    this.canWrite = false,
    this.canManage = false,
    this.canDeclare = false,
  });
}

/// Pourquoi une action est ouverte ou non. L'ordre est celui des contrôles :
/// un bouton se cache pour [notApplicable] et [forbidden], se grise pour
/// [busy] et [offline].
enum PayrollActionGate { allowed, notApplicable, forbidden, busy, offline }

/// La table « état × droit × réseau » du §1.3, et elle seule. Les contrôles de
/// fond (pointage clos, disponible, plafond) sont ailleurs.
abstract final class PayrollPaymentPolicy {
  /// [payment] `null` : rien n'existe encore. [monthLocked] : le calcul du
  /// mois est verrouillé (sans objet pour des arriérés, tous verrouillés).
  /// [hasRefusedMoney] : de l'argent déjà remis, refusé par le serveur, est
  /// rattaché au paiement ; il ne se supprime plus.
  static PayrollActionGate gate(
    PayrollPaymentAction action, {
    required PayrollPayment? payment,
    required PayrollRights rights,
    required bool online,
    bool monthLocked = false,
    bool hasRefusedMoney = false,
  }) {
    if (payment != null && payment.isDeleted) {
      return PayrollActionGate.notApplicable;
    }
    if (!_applies(action, payment) ||
        (action == PayrollPaymentAction.delete && hasRefusedMoney)) {
      return PayrollActionGate.notApplicable;
    }
    if (!_permits(action, rights)) return PayrollActionGate.forbidden;
    if (_isBusy(action, payment)) return PayrollActionGate.busy;
    if (!online && needsNetwork(action, monthLocked: monthLocked)) {
      return PayrollActionGate.offline;
    }
    return PayrollActionGate.allowed;
  }

  static bool needsNetwork(
    PayrollPaymentAction action, {
    bool monthLocked = false,
  }) => switch (action) {
    PayrollPaymentAction.withdraw ||
    PayrollPaymentAction.approve ||
    PayrollPaymentAction.reject ||
    PayrollPaymentAction.close ||
    PayrollPaymentAction.reviewConform ||
    PayrollPaymentAction.reviewFlag ||
    PayrollPaymentAction.cancelDeclaration => true,
    PayrollPaymentAction.declare => !monthLocked,
    _ => false,
  };

  static bool _applies(PayrollPaymentAction action, PayrollPayment? payment) {
    if (action == PayrollPaymentAction.read) return true;
    if (payment == null) {
      return action == PayrollPaymentAction.saveDraft ||
          action == PayrollPaymentAction.declare;
    }
    final status = payment.status;
    final settled =
        status == PayrollPaymentStatus.paid ||
        status == PayrollPaymentStatus.closed;
    final live = settled || status == PayrollPaymentStatus.approved;
    final review = payment.reviewStatus;
    final reviewable =
        payment.isDeclaration &&
        (review == PayrollReviewStatus.toReview ||
            review == PayrollReviewStatus.flagged);
    return switch (action) {
      PayrollPaymentAction.saveDraft ||
      PayrollPaymentAction.submit ||
      PayrollPaymentAction.declare => status == PayrollPaymentStatus.draft,
      PayrollPaymentAction.withdraw ||
      PayrollPaymentAction.approve ||
      PayrollPaymentAction.reject => status == PayrollPaymentStatus.submitted,
      PayrollPaymentAction.correct => status == PayrollPaymentStatus.rejected,
      PayrollPaymentAction.delete =>
        status == PayrollPaymentStatus.draft ||
            status == PayrollPaymentStatus.rejected,
      PayrollPaymentAction.disburse ||
      PayrollPaymentAction.close => status == PayrollPaymentStatus.approved,
      PayrollPaymentAction.reviewConform => reviewable && settled,
      PayrollPaymentAction.reviewFlag => reviewable && live,
      PayrollPaymentAction.cancelDeclaration =>
        payment.isDeclaration && live && review == PayrollReviewStatus.flagged,
      PayrollPaymentAction.addProof =>
        payment.isDeclaration &&
            live &&
            review != PayrollReviewStatus.conform &&
            review != PayrollReviewStatus.unknown,
      PayrollPaymentAction.read => true,
    };
  }

  static bool _permits(PayrollPaymentAction action, PayrollRights rights) =>
      switch (action) {
        PayrollPaymentAction.read => rights.canRead,
        PayrollPaymentAction.approve ||
        PayrollPaymentAction.reject ||
        PayrollPaymentAction.reviewConform ||
        PayrollPaymentAction.reviewFlag => rights.canManage,
        PayrollPaymentAction.declare ||
        PayrollPaymentAction.cancelDeclaration ||
        PayrollPaymentAction.addProof => rights.canDeclare,
        _ => rights.canWrite,
      };

  /// Un geste en vol retient les suivants. Exception : verser, sur une
  /// déclaration faite hors ligne (mois déjà verrouillé), et joindre une
  /// preuve, qui partent derrière elle.
  static bool _isBusy(PayrollPaymentAction action, PayrollPayment? payment) {
    final pending = payment?.pendingGesture;
    if (pending == null || action == PayrollPaymentAction.read) return false;
    final afterDeclaration =
        pending.kind == PayrollPaymentGestureKind.declare &&
        !pending.needsReceipt;
    // Corriger hors ligne ouvre la saisie : le brouillon suit la correction.
    final afterCorrection = pending.kind == PayrollPaymentGestureKind.correct;
    return switch (action) {
      PayrollPaymentAction.disburse ||
      PayrollPaymentAction.addProof => !afterDeclaration,
      PayrollPaymentAction.saveDraft ||
      PayrollPaymentAction.submit ||
      PayrollPaymentAction.declare ||
      PayrollPaymentAction.delete => !afterCorrection,
      _ => true,
    };
  }
}
