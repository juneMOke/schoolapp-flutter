import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_dependency_gate.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_push_failure.dart';
import 'package:school_app_flutter/core/offline/outbox_school_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/features/recouvrement/data/follow_up/payment_promise_dao.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_api.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_change_bus.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_dto.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_gestures.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_mark_dao.dart';

/// Le geste de suivi tel que le handler commun le lit.
typedef FollowUpGestureKey = ({
  String id,
  String studentId,
  String academicYearId,
  String? authorId,
});

/// Le squelette commun des deux envois du suivi (Recouvrement v3, § 2).
///
/// - **Aucun ordre entre les gestes d'une ligne** : le serveur tranche au
///   dernier écrit, sur l'heure du geste (§ 2.0).
/// - **Dépend de l'inscription** : tant que l'élève n'est pas accusé par le
///   serveur, le geste attend (`blocked`, sans consommer de tentative). Un
///   `UNKNOWN_STUDENT` ne peut alors venir que d'un élève vraiment inconnu,
///   et il est définitif (accord back du 2026-12-09).
/// - **REJECTED est définitif** : jamais rejoué ; la ligne locale est
///   défaite, et l'entrée passe en erreur pour que l'écran des échecs le
///   dise.
abstract class _FollowUpOutboxHandler<G>
    implements OutboxWriteAccess, OutboxSyncHandler {
  final RecoveryFollowUpApi api;
  final OutboxDependencyGate dependency;
  final RecoveryFollowUpChangeBus bus;
  final CurrentUserContext currentUser;
  final Map<String, dynamic> extras;
  final Clock now;

  const _FollowUpOutboxHandler({
    required this.api,
    required this.dependency,
    required this.bus,
    required this.currentUser,
    required this.extras,
    this.now = systemClock,
  });

  G? parse(Object? raw);
  FollowUpGestureKey describe(G gesture);
  Future<bool> holds(G gesture);
  Future<FollowUpGestureResult> push(G gesture);
  Future<void> apply(G gesture, FollowUpGestureResult result, String entryId);

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) =>
      kRecoveryFollowUpWriteAccess;

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final G? gesture;
    try {
      gesture = parse(jsonDecode(entry.payload));
    } catch (e) {
      return OutboxDispatchResult.failed('Payload illisible : $e');
    }
    if (gesture == null) {
      return const OutboxDispatchResult.failed('Geste de suivi incomplet');
    }
    final g = describe(gesture);
    final hold =
        outboxForeignSchoolHold(entry, currentUser.schoolId) ??
        OutboxDispatchResult.blockForeignAuthor(g.authorId, currentUser.uid);
    if (hold != null) return hold;

    // La ligne a disparu (refus d'un geste précédent) : rien à dire.
    if (!await holds(gesture)) return const OutboxDispatchResult.acked();

    final ready = await dependency(g.studentId, g.academicYearId);
    if (ready != OutboxDependencyState.ready) {
      return const OutboxDispatchResult.blocked(
        'Inscription pas encore accusée',
      );
    }

    final FollowUpGestureResult result;
    try {
      result = await push(gesture);
    } on DioException catch (e) {
      if (isOutboxPermissionDenial(e)) {
        return const OutboxDispatchResult.permissionDenied();
      }
      final failure = OutboxPushFailure.of(e);
      if (failure.isTransient) {
        return OutboxDispatchResult.retry(failure.reason);
      }
      // Lot refusé en entier (400, 422) : même issue qu'un geste refusé.
      return _settle(
        gesture,
        g,
        FollowUpGestureResult(
          id: g.id,
          status: FollowUpGestureStatus.rejected,
          code: failure.storedCode,
        ),
        entry.id,
      );
    } on FormatException catch (e) {
      return OutboxDispatchResult.retry(e.message);
    } catch (e) {
      return OutboxDispatchResult.retry(e.toString());
    }
    return _settle(gesture, g, result, entry.id);
  }

  Future<OutboxDispatchResult> _settle(
    G gesture,
    FollowUpGestureKey g,
    FollowUpGestureResult result,
    String entryId,
  ) async {
    await apply(gesture, result, entryId);
    bus.emit({g.studentId});
    return result.status == FollowUpGestureStatus.rejected
        ? OutboxDispatchResult.failed(result.code ?? 'REJECTED')
        : const OutboxDispatchResult.acked();
  }
}

/// L'envoi des marques « à renvoyer » (`POST /sync/recovery-marks`).
class RecoveryMarkOutboxHandler
    extends _FollowUpOutboxHandler<RecoveryMarkGesture> {
  final RecoveryMarkDao _dao;

  const RecoveryMarkOutboxHandler({
    required RecoveryMarkDao dao,
    required super.api,
    required super.dependency,
    required super.bus,
    required super.currentUser,
    required super.extras,
    super.now,
  }) : _dao = dao;

  @override
  String get aggregateType => RecoveryMarkDao.aggregateType;

  @override
  RecoveryMarkGesture? parse(Object? raw) => RecoveryMarkGesture.tryParse(raw);

  @override
  FollowUpGestureKey describe(RecoveryMarkGesture g) => (
    id: g.markId,
    studentId: g.studentId,
    academicYearId: g.academicYearId,
    authorId: g.authorId,
  );

  @override
  Future<bool> holds(RecoveryMarkGesture g) => _dao.holds(g.markId);

  @override
  Future<FollowUpGestureResult> push(RecoveryMarkGesture g) =>
      api.pushMark(extras, g);

  @override
  Future<void> apply(
    RecoveryMarkGesture g,
    FollowUpGestureResult result,
    String entryId,
  ) => _dao.applyResult(g, result, entryId: entryId, nowMs: now());
}

/// L'envoi des promesses de paiement (`POST /sync/payment-promises`).
class PaymentPromiseOutboxHandler
    extends _FollowUpOutboxHandler<PaymentPromiseGesture> {
  final PaymentPromiseDao _dao;

  const PaymentPromiseOutboxHandler({
    required PaymentPromiseDao dao,
    required super.api,
    required super.dependency,
    required super.bus,
    required super.currentUser,
    required super.extras,
    super.now,
  }) : _dao = dao;

  @override
  String get aggregateType => PaymentPromiseDao.aggregateType;

  @override
  PaymentPromiseGesture? parse(Object? raw) =>
      PaymentPromiseGesture.tryParse(raw);

  @override
  FollowUpGestureKey describe(PaymentPromiseGesture g) => (
    id: g.id,
    studentId: g.studentId,
    academicYearId: g.academicYearId,
    authorId: g.authorId,
  );

  @override
  Future<bool> holds(PaymentPromiseGesture g) => _dao.holds(g.id);

  @override
  Future<FollowUpGestureResult> push(PaymentPromiseGesture g) =>
      api.pushPromise(extras, g);

  @override
  Future<void> apply(
    PaymentPromiseGesture g,
    FollowUpGestureResult result,
    String entryId,
  ) => _dao.applyResult(g, result, entryId: entryId, nowMs: now());
}
