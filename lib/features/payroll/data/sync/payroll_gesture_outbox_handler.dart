import 'package:school_app_flutter/features/staff/data/sync/staff_outbox_dispatch.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/outbox_push_access.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_dao.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_gesture_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_write_dao.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_fingerprint_json.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_outbox_handler.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_sync_api.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_write_requests.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_gesture.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_contract_write_dao.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_push_failure.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';

/// `PAYROLL_GESTURE` — soumettre, renvoyer, valider, rouvrir.
///
/// **Attend** ce qui a été posé avant lui sur le même mois — éléments
/// variables, saisies de rubriques, avances qui commencent ce mois-là, gestes aînés : l'empreinte
/// envoyée a été calculée avec eux, le serveur doit les avoir.
///
/// Un refus `PAYROLL_STALE` garde les chiffres du serveur pour l'écran de
/// confrontation.
class PayrollGestureOutboxHandler
    extends PayrollOutboxHandler<PayrollGestureRequestDto> {
  final PayrollSyncApi _api;
  final PayrollGestureDao _gestures;
  final PayrollDao _payrolls;
  final int Function() _now;

  PayrollGestureOutboxHandler({
    required PayrollSyncApi api,
    required PayrollGestureDao gestures,
    required PayrollDao payrolls,
    required super.outbox,
    required super.currentUser,
    required super.extras,
    int Function()? now,
  }) : _api = api,
       _gestures = gestures,
       _payrolls = payrolls,
       _now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  @override
  String get aggregateType => PayrollOutbox.gesture;

  /// L'économe soumet sous `hr.pay.write` ; renvoyer, valider et rouvrir
  /// exigent en plus `hr.pay.manage`, vérifié dans le code du serveur
  /// (`PayrollGestureService.requirePermission`).
  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) {
    final request = StaffOutboxDispatch.decode(entry.payload, parse);
    if (request == null) return null;
    return switch (PayrollGestureKind.fromWire(request.kind)) {
      PayrollGestureKind.submit => kPayrollWriteAccess,
      null => null,
      _ => kPayrollDirectionGesturePushAccess,
    };
  }

  @override
  Set<String> get waitsFor => const {
    PayrollOutbox.variables,
    PayrollOutbox.deduction,
    // Le taux du mois entre dans l'empreinte (« à verser ») : un geste qui
    // le doublerait serait recalculé à 100 % et refusé.
    PayrollOutbox.payoutPolicy,
    PayrollOutbox.gesture,
    PayrollOutbox.advance,
  };

  /// Soumettre et valider portent l'empreinte d'un calcul qui lit aussi les
  /// contrats, les profils, les réglages, le catalogue des rubriques et
  /// **toutes** les avances (une avance
  /// commencée plus tôt a encore des échéances ce mois-ci) : ce qui en a été écrit avant sur
  /// la tablette part d'abord, sinon le serveur trouverait d'autres chiffres.
  @override
  Set<String> waitsForAnyOf(PayrollGestureRequestDto request) =>
      PayrollGestureKind.fromWire(request.kind)?.carriesFingerprint ?? false
      ? calculationInputs
      : const {};

  /// Les contrats, posés ou corrigés.
  static const Set<String> contractInputs = {
    StaffContractWriteDao.contractAggregateType,
    StaffContractWriteDao.correctionAggregateType,
  };

  /// Partagé avec les paiements qui verrouillent le mois (Paie v2).
  static const Set<String> calculationInputs = {
    PayrollOutbox.advance,
    PayrollOutbox.advanceCancellation,
    ...contractInputs,
    PayrollOutbox.settings,
    PayrollOutbox.deductionType,
    PayrollOutbox.profile,
    // Le paiement d'une dépense d'avance fait naître l'avance au serveur (B5).
    ExpenseWriteDao.gestureAggregateType,
  };

  @override
  PayrollGestureRequestDto? parse(Object? raw) =>
      PayrollGestureRequestDto.tryParse(raw);

  @override
  Future<void> send(PayrollGestureRequestDto request, String schoolId) async {
    final payroll = await _api.submitGesture(extras, request.toJson());
    final from = PayrollGestureKind.fromWire(request.kind)?.source;
    if (from != null) {
      await _payrolls.applyAck(
        payroll,
        from: from.wire,
        schoolId: schoolId,
        nowMs: _now(),
      );
    }
    await _gestures.mark(request.gestureId, RecordSyncState.synced);
  }

  @override
  Future<bool> reject(
    PayrollGestureRequestDto request,
    StaffPushFailure failure,
    String schoolId,
  ) async {
    // Les chiffres du serveur sont rangés sous `details.server`
    // (`ApiErrorResponse.details`).
    final details = failure.body is Map
        ? (failure.body! as Map)['details']
        : null;
    await _gestures.mark(
      request.gestureId,
      RecordSyncState.failed,
      code: failure.storedCode,
      reason: failure.reason,
      serverState:
          failure.detailCode == PayrollGesture.staleCode && details is Map
          ? PayrollFingerprintJson.tryParse(details['server'])
          : null,
    );
    return true;
  }
}
