import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_money_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_outbox_handler.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_wire.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_write_dao.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_gesture_outbox_handler.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_refusal.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_outbox_dispatch.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_push_failure.dart';

/// `PAYROLL_PAYMENT` — le brouillon d'un paiement, dernier écrit gagnant.
class PayrollPaymentDraftHandler extends PayrollPaymentOutboxHandler {
  PayrollPaymentDraftHandler({
    required super.api,
    required super.payments,
    required super.refusals,
    required super.disbursements,
    required super.outbox,
    required super.currentUser,
    required super.extras,
    super.now,
  });

  @override
  String get aggregateType => PayrollOutbox.payment;

  @override
  String get envelope => PayrollPaymentWire.payment;

  @override
  Set<String> waitsForAnyOf(PayrollEnvelope request) =>
      PayrollPaymentOutboxHandler.staffInputs;

  @override
  Future<Map<String, Set<String>>> waitsForOthers(
    PayrollEnvelope request,
  ) async => linkedTo(PayrollPaymentOutboxHandler.originsOf(request.body));

  static String _sentAt(PayrollEnvelope request) =>
      request.body.text('clientUpdatedAt') ?? '';

  @override
  Future<void> send(PayrollEnvelope request, String schoolId) async {
    final ack = await api.submitDraft(extras, request.toJson());
    final paymentId = paymentIdOf(request);
    await applyAck(
      ack,
      schoolId,
      ackedClientUpdatedAt: _sentAt(request),
      // Sans corps lisible, l'accusé vaut quand même : rien n'attend plus.
      own: (txn) => txn.update(
        PayrollPaymentWriteDao.table,
        {
          'sync_status': RecordSyncState.synced.dbValue,
          'sync_error': null,
          'sync_error_code': null,
        },
        where: 'id = ? AND client_updated_at = ?',
        whereArgs: [paymentId, _sentAt(request)],
      ),
    );
  }

  @override
  Future<bool> reject(
    PayrollEnvelope request,
    StaffPushFailure failure,
    String schoolId,
  ) => refusals.refuseDraft(
    paymentIdOf(request),
    sentClientUpdatedAt: _sentAt(request),
    code: failure.storedCode,
    reason: failure.reason,
    details: failure.details,
    nowMs: now(),
  );
}

/// `PAYROLL_PAYMENT_GESTURE` — soumettre, retirer, approuver, refuser,
/// corriger, supprimer, clore, vérifier.
class PayrollPaymentGestureHandler extends PayrollPaymentOutboxHandler {
  PayrollPaymentGestureHandler({
    required super.api,
    required super.payments,
    required super.refusals,
    required super.disbursements,
    required super.outbox,
    required super.currentUser,
    required super.extras,
    super.now,
  });

  @override
  String get aggregateType => PayrollOutbox.paymentGesture;

  @override
  String get envelope => PayrollPaymentWire.gesture;

  static PayrollPaymentGestureKind kindOf(PayrollEnvelope request) =>
      PayrollPaymentGestureKind.fromWire(request.body.text('kind'));

  static String _gestureId(PayrollEnvelope request) =>
      request.body.text('gestureId') ?? '';

  /// Le droit de chaque geste (§1.3), jamais plus.
  static ModuleAccess? accessOf(PayrollPaymentGestureKind kind) =>
      switch (kind) {
        PayrollPaymentGestureKind.approve ||
        PayrollPaymentGestureKind.reject ||
        PayrollPaymentGestureKind.reviewConform ||
        PayrollPaymentGestureKind.reviewFlag => kPayrollManageAccess,
        PayrollPaymentGestureKind.declare ||
        PayrollPaymentGestureKind.cancelDeclaration => kPayrollDeclareAccess,
        PayrollPaymentGestureKind.unknown => null,
        _ => kPayrollWriteAccess,
      };

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) {
    final request = StaffOutboxDispatch.decode(entry.payload, parse);
    return request == null ? null : accessOf(kindOf(request));
  }

  /// Un geste qui verrouille le mois porte l'empreinte du livre : tout ce que
  /// le calcul a lu part d'abord.
  @override
  Set<String> waitsForAnyOf(PayrollEnvelope request) =>
      request.body['payrollExpected'] == null
      ? const {}
      : PayrollGestureOutboxHandler.calculationInputs;

  @override
  Future<Map<String, Set<String>>> waitsForOthers(
    PayrollEnvelope request,
  ) async {
    final paymentId = paymentIdOf(request);
    final kind = kindOf(request);
    // Clore attend aussi les annulations de ses versements : le reste libéré
    // en dépend.
    if (!kind.carriesDigest && kind != PayrollPaymentGestureKind.close) {
      return const {};
    }
    return {
      ...linkedTo(await payments.originsOf(paymentId)),
      if (kind.carriesDigest) ...await sharingWith(paymentId),
    };
  }

  @override
  Future<OutboxDispatchResult?> hold(
    PayrollEnvelope request,
    String schoolId,
  ) async {
    final paymentId = paymentIdOf(request);
    final payment = await payments.find(paymentId, schoolId: schoolId);
    if (payment == null || payment.syncState != RecordSyncState.failed) {
      return null;
    }
    // Le contenu est refusé : le serveur n'a pas ce que ce geste approuve.
    switch (kindOf(request)) {
      case PayrollPaymentGestureKind.submit:
        await refusals.refuseGesture(
          paymentId,
          _gestureId(request),
          code: PayrollPaymentRefusal.parentRefused,
          reason: payment.syncError ?? PayrollPaymentRefusal.parentRefused,
          details: null,
        );
        return const OutboxDispatchResult.failed(
          PayrollPaymentRefusal.parentRefused,
        );
      case PayrollPaymentGestureKind.delete
          when !await payments.isKnownByServer(paymentId):
        await refusals.deleteUnknown(
          paymentId,
          _gestureId(request),
          nowMs: now(),
        );
        return const OutboxDispatchResult.acked();
      case _:
        return null;
    }
  }

  @override
  Future<void> send(PayrollEnvelope request, String schoolId) async {
    final ack = await api.submitGesture(extras, request.toJson());
    await applyAck(
      ack,
      schoolId,
      own: (txn) async {
        await PayrollPaymentOutboxHandler.acknowledgeGesture(
          txn,
          _gestureId(request),
        );
        // Un paiement supprimé peut revenir sans corps.
        if (kindOf(request) == PayrollPaymentGestureKind.delete) {
          await txn.update(
            PayrollPaymentWriteDao.table,
            {'deleted_at': request.body.text('clientRecordedAt')},
            where: 'id = ? AND deleted_at IS NULL',
            whereArgs: [paymentIdOf(request)],
          );
        }
      },
    );
  }

  @override
  Future<bool> reject(
    PayrollEnvelope request,
    StaffPushFailure failure,
    String schoolId,
  ) async {
    await refusals.refuseGesture(
      paymentIdOf(request),
      _gestureId(request),
      code: failure.storedCode,
      reason: failure.reason,
      details: failure.details,
    );
    return true;
  }
}

/// `PAYROLL_PAYMENT_DISBURSEMENT` — l'argent remis à un agent, tous ses
/// éléments ensemble.
///
/// **L'argent est sorti avant que le serveur ne réponde.** Un refus ne touche
/// que cet agent, n'efface rien, et laisse ses versements « à régulariser ».
/// Annulé sur la tablette avant l'envoi, il part quand même : l'annulation le
/// suit. Le serveur l'a peut-être déjà reçu, un accusé se perd.
class PayrollPaymentDisbursementHandler extends PayrollPaymentOutboxHandler {
  PayrollPaymentDisbursementHandler({
    required super.api,
    required super.payments,
    required super.refusals,
    required super.disbursements,
    required super.outbox,
    required super.currentUser,
    required super.extras,
    super.members,
    super.now,
  });

  @override
  String get aggregateType => PayrollOutbox.paymentDisbursement;

  @override
  String get envelope => PayrollPaymentWire.disbursement;

  /// Le versement d'un autre agent n'est pas un prérequis : bloqué, il ne
  /// retient que lui.
  @override
  Set<String> get waitsFor => const {
    PayrollOutbox.payment,
    PayrollOutbox.paymentGesture,
    PayrollOutbox.paymentDeclaration,
  };

  @override
  String? staffMemberOf(PayrollEnvelope request) =>
      request.body.text('staffMemberId');

  @override
  Future<Map<String, Set<String>>> waitsForOthers(
    PayrollEnvelope request,
  ) async => linkedTo(
    PayrollPaymentOutboxHandler.originsOf({
      'lines': [request.body],
    }),
  );

  /// L'entrée se retrouve par son contenu : le premier versement porte
  /// `push_entry_id`.
  Future<void> _settle(
    PayrollEnvelope request,
    RecordSyncState state, {
    String? code,
    String? reason,
  }) => payments.store.transaction((txn) async {
    final entryId = request.body.text('entryId');
    if (entryId == null) return;
    await PayrollPaymentMoneyDao.settle(
      txn,
      entryId,
      state,
      code: code,
      reason: reason,
    );
  });

  /// Une déclaration refusée ne paiera personne : le versement qui la suivait
  /// ne part pas, et le dit.
  @override
  Future<OutboxDispatchResult?> hold(
    PayrollEnvelope request,
    String schoolId,
  ) async {
    final payment = await payments.find(
      paymentIdOf(request),
      schoolId: schoolId,
    );
    final declarationRefused =
        payment != null &&
        payment.serverStatus == PayrollPaymentStatus.draft &&
        payment.pendingGesture == null &&
        payment.gestures.any(
          (g) => g.isRefused && g.kind == PayrollPaymentGestureKind.declare,
        );
    if (!declarationRefused) return null;
    await _settle(
      request,
      RecordSyncState.failed,
      code: PayrollPaymentRefusal.parentRefused,
      reason: payment.syncError,
    );
    return const OutboxDispatchResult.failed(
      PayrollPaymentRefusal.parentRefused,
    );
  }

  @override
  Future<void> send(PayrollEnvelope request, String schoolId) async {
    final wire = request.toJson();
    wire[envelope] = {...request.body}..remove('entryId');
    final ack = await api.submitDisbursement(extras, wire);
    await _settle(request, RecordSyncState.synced);
    await applyAck(ack, schoolId, own: (_) async {});
  }

  @override
  Future<bool> reject(
    PayrollEnvelope request,
    StaffPushFailure failure,
    String schoolId,
  ) async {
    await _settle(
      request,
      RecordSyncState.failed,
      code: failure.storedCode,
      reason: failure.reason,
    );
    return true;
  }
}
