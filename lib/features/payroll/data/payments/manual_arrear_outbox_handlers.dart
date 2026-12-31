import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_store.dart';
import 'package:school_app_flutter/features/payroll/data/payments/manual_arrear_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_api.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_outbox_handler.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_step_handlers.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_wire.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_proof_sender.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_thread_dao.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_outbox_handler.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_outbox_dispatch.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_push_failure.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Ce que partagent les envois d'un arriéré créé à la main (contrat §5).
abstract class _ManualArrearHandler
    extends PayrollOutboxHandler<PayrollEnvelope> {
  final PayrollPaymentApi _api;
  final ManualArrearDao _arrears;
  final PayrollStore _store;
  final int Function() _now;

  _ManualArrearHandler({
    required PayrollPaymentApi api,
    required ManualArrearDao arrears,
    required DatabaseExecutor db,
    required super.outbox,
    required super.currentUser,
    required super.extras,
    int Function()? now,
  }) : _api = api,
       _arrears = arrears,
       _store = PayrollStore(db),
       _now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  @override
  Set<String> get waitsFor => PayrollOutbox.manualArrearSteps;

  Future<void> _applyAck(
    PayrollPaymentAck ack,
    String schoolId, {
    required Future<void> Function(DatabaseExecutor txn) own,
    String? ackedClientUpdatedAt,
  }) => _store.transaction((txn) async {
    await own(txn);
    final arrear = ack.manualArrear;
    if (arrear == null) return;
    await _arrears.applyServer(
      txn,
      arrear,
      schoolId: schoolId,
      nowMs: _now(),
      ackedClientUpdatedAt: ackedClientUpdatedAt,
    );
  });
}

/// `PAYROLL_MANUAL_ARREAR` et `PAYROLL_MANUAL_ARREAR_DECLARATION` — soumettre
/// (ou soumettre de nouveau) et déclarer. Aucun argent ne sort ici : un refus
/// rouvre la saisie.
class ManualArrearSendHandler extends _ManualArrearHandler {
  final PayrollProofSender _proofs;

  /// Déclare au lieu de soumettre.
  final bool declares;

  ManualArrearSendHandler({
    required this.declares,
    required PayrollProofSender proofs,
    required super.api,
    required super.arrears,
    required super.db,
    required super.outbox,
    required super.currentUser,
    required super.extras,
    super.now,
  }) : _proofs = proofs;

  @override
  String get aggregateType => declares
      ? PayrollOutbox.manualArrearDeclaration
      : PayrollOutbox.manualArrear;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) =>
      declares ? kPayrollDeclareAccess : kPayrollWriteAccess;

  @override
  Set<String> waitsForAnyOf(PayrollEnvelope request) =>
      PayrollPaymentOutboxHandler.staffInputs;

  @override
  PayrollEnvelope? parse(Object? raw) {
    final request = PayrollEnvelope.tryParse(
      raw,
      PayrollPaymentWire.manualArrear,
    );
    return request?.body.text('id') == null ? null : request;
  }

  static String _id(PayrollEnvelope request) => request.body.text('id')!;

  static String _sentAt(PayrollEnvelope request) =>
      request.body.text('clientUpdatedAt') ?? '';

  @override
  Future<void> send(PayrollEnvelope request, String schoolId) async {
    final files = await _proofs.load(
      request.body.texts(PayrollPaymentWire.proofIds),
    );
    final wire = PayrollEnvelope(
      name: PayrollPaymentWire.manualArrear,
      body: {
        ...request.body,
        PayrollPaymentWire.proofIds: [for (final file in files) file.id],
      },
      authorId: request.authorId,
    ).toJson();
    final ack = declares
        ? await _api.declareManualArrear(extras, wire, files)
        : await _api.submitManualArrear(extras, wire, files);
    await _applyAck(
      ack,
      schoolId,
      ackedClientUpdatedAt: _sentAt(request),
      own: (txn) async {
        await PayrollProofSender.acknowledge(txn, files);
        if (request.body.text('gestureId') case final String gestureId) {
          await PayrollThreadDao.markGesture(
            txn,
            gestureId,
            RecordSyncState.synced,
          );
        }
        await txn.update(
          ManualArrearDao.table,
          {
            'sync_status': RecordSyncState.synced.dbValue,
            'sync_error': null,
            'sync_error_code': null,
          },
          where: 'id = ? AND client_updated_at = ?',
          whereArgs: [_id(request), _sentAt(request)],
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
    if (await _proofs.drop(
      request.body.texts(PayrollPaymentWire.proofIds),
      failure,
    )) {
      return false;
    }
    return _arrears.refuseSend(
      _id(request),
      sentClientUpdatedAt: _sentAt(request),
      code: failure.storedCode,
      reason: failure.reason,
      details: failure.details,
      declarationGestureId: request.body.text('gestureId'),
    );
  }
}

/// `PAYROLL_MANUAL_ARREAR_GESTURE` — approuver, refuser, vérifier, annuler,
/// retirer.
class ManualArrearGestureHandler extends _ManualArrearHandler {
  ManualArrearGestureHandler({
    required super.api,
    required super.arrears,
    required super.db,
    required super.outbox,
    required super.currentUser,
    required super.extras,
    super.now,
  });

  static const String ownerField = 'manualArrearId';

  @override
  String get aggregateType => PayrollOutbox.manualArrearGesture;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) {
    final request = StaffOutboxDispatch.decode(entry.payload, parse);
    return request == null
        ? null
        : PayrollPaymentGestureHandler.accessOf(
            PayrollPaymentGestureKind.fromWire(request.body.text('kind')),
          );
  }

  @override
  PayrollEnvelope? parse(Object? raw) {
    final request = PayrollEnvelope.tryParse(raw, PayrollPaymentWire.gesture);
    return request?.body.text(ownerField) == null ||
            request?.body.text('gestureId') == null
        ? null
        : request;
  }

  @override
  Future<void> send(PayrollEnvelope request, String schoolId) async {
    final ack = await _api.submitManualArrearGesture(extras, request.toJson());
    await _applyAck(
      ack,
      schoolId,
      own: (txn) => PayrollThreadDao.markGesture(
        txn,
        request.body.text('gestureId')!,
        RecordSyncState.synced,
      ),
    );
  }

  @override
  Future<bool> reject(
    PayrollEnvelope request,
    StaffPushFailure failure,
    String schoolId,
  ) async {
    await _arrears.refuseGesture(
      request.body.text(ownerField)!,
      request.body.text('gestureId')!,
      code: failure.storedCode,
      reason: failure.reason,
      details: failure.details,
    );
    return true;
  }
}

/// `PAYROLL_MANUAL_ARREAR_PROOF` — une preuve ajoutée après l'envoi, sous
/// `hr.pay.write` : une reprise soumise à la direction a sa preuve elle aussi.
class ManualArrearProofHandler extends _ManualArrearHandler {
  final PayrollProofSender _proofs;

  ManualArrearProofHandler({
    required PayrollProofSender proofs,
    required super.api,
    required super.arrears,
    required super.db,
    required super.outbox,
    required super.currentUser,
    required super.extras,
    super.now,
  }) : _proofs = proofs;

  static const String envelopeName = 'proof';

  @override
  String get aggregateType => PayrollOutbox.manualArrearProof;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kPayrollWriteAccess;

  /// L'arriéré d'abord ; un geste en attente ne retient pas une preuve.
  @override
  Set<String> get waitsFor => const {
    PayrollOutbox.manualArrear,
    PayrollOutbox.manualArrearDeclaration,
  };

  @override
  PayrollEnvelope? parse(Object? raw) {
    final request = PayrollEnvelope.tryParse(raw, envelopeName);
    return request?.body.text('id') == null ||
            request?.body.text(ManualArrearGestureHandler.ownerField) == null
        ? null
        : request;
  }

  @override
  Future<void> send(PayrollEnvelope request, String schoolId) async {
    final files = await _proofs.load([request.body.text('id')!]);
    // Perdue ou déjà retirée : il n'y a plus rien à joindre.
    if (files.isEmpty) return;
    final ack = await _api.addManualArrearProof(
      extras,
      arrearId: request.body.text(ManualArrearGestureHandler.ownerField)!,
      authorId: request.authorId,
      proof: files.single,
    );
    await _applyAck(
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
    await _proofs.refuse(request.body.text('id')!, failure);
    return true;
  }
}
