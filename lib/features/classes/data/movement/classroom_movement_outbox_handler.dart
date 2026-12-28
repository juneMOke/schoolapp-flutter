import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/outbox_push_access.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_dependency_gate.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_gesture.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_push_failure.dart';
import 'package:school_app_flutter/core/offline/outbox_school_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_api.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_dto.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_read_dao.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_sync_dao.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_write_dao.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';

/// Envoie un mouvement de classe.
///
/// **Ordre par niveau** : un geste attend les plus anciens du même niveau, et
/// un retrait suit toujours le placement qu'il annule.
///
/// **Dépend des inscriptions** : un lot attend que ses élèves soient connus du
/// serveur. Une inscription refusée sort son élève du lot au lieu de retenir
/// les autres (contrat F3) — seulement tant que le lot n'est jamais parti, car
/// un même identifiant ne peut pas porter deux contenus.
class ClassroomMovementOutboxHandler
    implements OutboxWriteAccess, OutboxSyncHandler {
  final ClassroomMovementApi _api;
  final ClassroomMovementReadDao _read;
  final ClassroomMovementSyncDao _sync;
  final OutboxDao _outbox;
  final OutboxDependencyGate _dependency;
  final ClassroomMovementChangeBus _bus;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _extras;
  final Clock _now;

  const ClassroomMovementOutboxHandler({
    required ClassroomMovementApi api,
    required ClassroomMovementReadDao read,
    required ClassroomMovementSyncDao sync,
    required OutboxDao outbox,
    required OutboxDependencyGate dependency,
    required ClassroomMovementChangeBus bus,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> extras,
    Clock now = systemClock,
  }) : _api = api,
       _read = read,
       _sync = sync,
       _outbox = outbox,
       _dependency = dependency,
       _bus = bus,
       _currentUser = currentUser,
       _extras = extras,
       _now = now;

  /// Refus qui disent d'attendre : le prérequis n'est pas encore au serveur.
  static const _awaited = [
    'ENROLLMENT_NOT_YET_SYNCED',
    'MOVEMENT_NOT_YET_SYNCED',
  ];

  /// Rangé sur un geste qui n'a plus d'objet avant même d'être parti.
  static const abandoned = 'ABANDONED';

  @override
  String get aggregateType => ClassroomMovementWriteDao.aggregateType;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kClassroomAssignPushAccess;

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final hold =
        outboxForeignSchoolHold(entry, _currentUser.schoolId) ??
        OutboxDispatchResult.blockForeignAuthor(
          outboxAuthorOf(entry),
          _currentUser.uid,
        );
    if (hold != null) return hold;

    final id = _movementIdOf(entry);
    if (id == null) {
      return const OutboxDispatchResult.failed('Mouvement illisible');
    }
    var movement = await _read.byId(id);
    // Effacé, ou déjà jugé : rien à dire.
    if (movement == null || movement.syncState != RecordSyncState.pending) {
      return const OutboxDispatchResult.acked();
    }
    if (await _outbox.hasOlderPending(
      entryId: entry.id,
      aggregateId: entry.aggregateId,
      types: {aggregateType},
    )) {
      return const OutboxDispatchResult.blocked(
        'Un geste plus ancien de ce niveau attend',
      );
    }
    if (movement.kind == MovementKind.undo) {
      // L'original refusé, il n'y a plus rien à annuler.
      final original = await _read.byId(movement.revertsId ?? '');
      if (original?.syncState == RecordSyncState.failed) {
        return _abandon(movement);
      }
    } else {
      final waiting = await _settleEnrollments(movement);
      if (waiting != null) return waiting;
      movement = await _read.byId(id);
      if (movement == null) return const OutboxDispatchResult.acked();
      if (movement.lines.isEmpty) return _abandon(movement);
    }
    if (!await _sync.markSent(id, _now())) {
      return const OutboxDispatchResult.acked();
    }
    return _push(entry, movement);
  }

  static String? _movementIdOf(OutboxEntry entry) {
    try {
      final payload = jsonDecode(entry.payload);
      return payload is Map ? payload['movementId'] as String? : null;
    } catch (_) {
      return null;
    }
  }

  /// Rend l'attente s'il en faut une ; retire du lot les inscriptions
  /// refusées.
  Future<OutboxDispatchResult?> _settleEnrollments(ClassroomMovement m) async {
    var waiting = false;
    final refused = <String>[];
    for (final line in m.lines) {
      switch (await _dependency(line.studentId, m.academicYearId)) {
        case OutboxDependencyState.ready:
          break;
        case OutboxDependencyState.waiting:
          waiting = true;
        case OutboxDependencyState.parentFailed:
          refused.add(line.studentId);
      }
    }
    if (refused.isNotEmpty) {
      if (await _sync.wasSent(m.id)) {
        waiting = true;
      } else {
        for (final studentId in refused) {
          await _sync.dropLine(m.id, studentId);
        }
        _bus
          ..emit({m.schoolLevelId})
          ..announce(
            MovementVerdict(
              movementId: m.id,
              schoolLevelId: m.schoolLevelId,
              skipped: refused.length,
            ),
          );
      }
    }
    return waiting
        ? const OutboxDispatchResult.blocked('Inscription pas encore accusée')
        : null;
  }

  Future<OutboxDispatchResult> _abandon(ClassroomMovement m) async {
    await _sync.refuse(m.id, abandoned);
    _bus.emit({m.schoolLevelId});
    return const OutboxDispatchResult.acked();
  }

  Future<OutboxDispatchResult> _push(
    OutboxEntry entry,
    ClassroomMovement movement,
  ) async {
    final MovementAck ack;
    try {
      ack = await _api.push(
        _extras,
        withOutboxAuthor(movementBody(movement), entry),
      );
    } on DioException catch (e) {
      if (isOutboxPermissionDenial(e)) {
        return const OutboxDispatchResult.permissionDenied();
      }
      return _onFailure(movement, OutboxPushFailure.of(e));
    } catch (e) {
      return OutboxDispatchResult.retry(e.toString());
    }
    await _sync.applyAck(movement, ack, nowMs: _now());
    _bus.emit({movement.schoolLevelId});
    // Déjà dans la classe demandée : rien à signaler.
    final skipped = ack.lines
        .where((l) => !l.isApplied && l.reason != 'ALREADY_THERE')
        .length;
    if (skipped > 0) {
      _bus.announce(
        MovementVerdict(
          movementId: movement.id,
          schoolLevelId: movement.schoolLevelId,
          skipped: skipped,
        ),
      );
    }
    return const OutboxDispatchResult.acked();
  }

  Future<OutboxDispatchResult> _onFailure(
    ClassroomMovement movement,
    OutboxPushFailure failure,
  ) async {
    if (_awaited.any(failure.awaits)) {
      return OutboxDispatchResult.blocked(failure.reason);
    }
    if (failure.isTransient) return OutboxDispatchResult.retry(failure.reason);
    await _sync.refuse(movement.id, failure.storedCode);
    _bus
      ..emit({movement.schoolLevelId})
      ..announce(
        MovementVerdict(
          movementId: movement.id,
          schoolLevelId: movement.schoolLevelId,
          refusal: failure.storedCode,
        ),
      );
    return OutboxDispatchResult.failed(failure.reason);
  }
}
