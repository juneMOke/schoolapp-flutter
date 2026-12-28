import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/outbox_push_access.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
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
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_enrollments.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_read_dao.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_sync_dao.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_write_dao.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';

/// Envoie un mouvement de classe.
///
/// **Ordre par élève** : un geste attend les plus anciens du même auteur sur
/// l'un de ses élèves, et une annulation suit toujours le geste qu'elle annule.
/// Deux gestes sans élève commun ne s'attendent jamais.
///
/// **Dépend des inscriptions** : un lot attend que ses élèves soient connus du
/// serveur. Une inscription refusée sort son élève du lot au lieu de retenir
/// les autres (contrat F3) — seulement tant que le lot n'est jamais parti, car
/// un même identifiant ne peut pas porter deux contenus. Un doublon à rattacher
/// part dans un mouvement à lui, qui l'attend.
class ClassroomMovementOutboxHandler
    implements OutboxWriteAccess, OutboxSyncHandler {
  final ClassroomMovementApi _api;
  final ClassroomMovementReadDao _read;
  final ClassroomMovementSyncDao _sync;
  final EnrollmentStandings _enrollments;
  final IdGenerator _ids;
  final ClassroomMovementChangeBus _bus;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _extras;
  final Clock _now;

  const ClassroomMovementOutboxHandler({
    required ClassroomMovementApi api,
    required ClassroomMovementReadDao read,
    required ClassroomMovementSyncDao sync,
    required EnrollmentStandings enrollments,
    required IdGenerator ids,
    required ClassroomMovementChangeBus bus,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> extras,
    Clock now = systemClock,
  }) : _api = api,
       _read = read,
       _sync = sync,
       _enrollments = enrollments,
       _ids = ids,
       _bus = bus,
       _currentUser = currentUser,
       _extras = extras,
       _now = now;

  /// Refus qui disent d'attendre : le prérequis n'est pas encore au serveur.
  static const _awaited = [
    'ENROLLMENT_NOT_YET_SYNCED',
    'MOVEMENT_NOT_YET_SYNCED',
  ];

  static const _alreadyReverted = 'MOVEMENT_ALREADY_REVERTED';

  /// Rangé sur un geste qui n'a plus d'objet avant même d'être parti.
  static const abandoned = 'ABANDONED';

  @override
  String get aggregateType => ClassroomMovementWriteDao.aggregateType;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kClassroomAssignPushAccess;

  static const refusedForGood =
      'Mouvement refusé par le serveur : refaites le geste dans Répartition '
      'des élèves';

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
    // Effacé, ou déjà accepté : rien à dire.
    if (movement == null) return const OutboxDispatchResult.acked();
    // Refusé, puis renvoyé à la main : les élèves ont retrouvé leur place, le
    // geste ne se rejoue pas. L'erreur reste, avec ce qu'il y a à faire.
    if (movement.syncState == RecordSyncState.failed) {
      return const OutboxDispatchResult.failed(refusedForGood);
    }
    if (movement.syncState != RecordSyncState.pending) {
      return const OutboxDispatchResult.acked();
    }
    if (await _read.waitsForOlder(id)) {
      return const OutboxDispatchResult.blocked(
        'Un geste plus ancien sur le même élève attend',
      );
    }
    if (movement.kind == MovementKind.undo) {
      // L'original refusé, il n'y a plus rien à annuler.
      final original = await _read.byId(movement.revertsId ?? '');
      if (original?.syncState == RecordSyncState.failed) {
        return _abandon(movement);
      }
    } else {
      final waiting = await _settleEnrollments(movement, entry);
      if (waiting != null) return waiting;
      movement = await _read.byId(id);
      if (movement == null) return const OutboxDispatchResult.acked();
      if (movement.effective.isEmpty) return _abandon(movement);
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
  /// refusées. Un lot déjà parti ne se juge plus : son contenu est figé, et ses
  /// élèves étaient connus au départ.
  Future<OutboxDispatchResult?> _settleEnrollments(
    ClassroomMovement m,
    OutboxEntry entry,
  ) async {
    if (await _sync.wasSent(m.id)) return null;
    final standings = await _enrollments(
      m.effective.map((l) => l.studentId),
      m.academicYearId,
    );
    List<String> those(EnrollmentStanding standing) => [
      for (final MapEntry(:key, :value) in standings.entries)
        if (value == standing) key,
    ];
    final refused = those(EnrollmentStanding.refused);
    for (final studentId in refused) {
      await _sync.dropLine(m.id, studentId);
    }
    final repairable = those(EnrollmentStanding.repairable);
    final others = m.effective.length - refused.length - repairable.length;
    if (others > 0) {
      for (final studentId in repairable) {
        await _sync.splitLine(
          movementId: m.id,
          studentId: studentId,
          toMovementId: _ids.newId(),
          entry: entry,
          nowMs: _now(),
        );
      }
    }
    if (refused.isNotEmpty) {
      _bus
        ..emit({m.schoolLevelId})
        ..announce(
          MovementVerdict(
            movementId: m.id,
            schoolLevelId: m.schoolLevelId,
            enrollmentRefused: refused.length,
            schoolId: _currentUser.schoolId,
          ),
        );
    }
    final waits =
        those(EnrollmentStanding.awaited).isNotEmpty ||
        (others == 0 && repairable.isNotEmpty);
    return waits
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
    final skipped = ack.lines
        .where((l) => !l.isApplied && !_isWhereAsked(movement, l))
        .length;
    if (skipped > 0) {
      _bus.announce(
        MovementVerdict(
          movementId: movement.id,
          schoolLevelId: movement.schoolLevelId,
          skipped: skipped,
          schoolId: _currentUser.schoolId,
        ),
      );
    }
    return const OutboxDispatchResult.acked();
  }

  /// L'élève est déjà dans la classe demandée : rien à signaler. À
  /// l'inscription, le serveur place lui-même dans une classe unique.
  static bool _isWhereAsked(ClassroomMovement movement, MovementLineAck ack) {
    if (ack.reason == 'ALREADY_THERE') return true;
    final asked = movement.lines
        .where((l) => l.studentId == ack.studentId)
        .firstOrNull
        ?.to;
    return asked != null && ack.membership?.classroomId == asked;
  }

  Future<OutboxDispatchResult> _onFailure(
    ClassroomMovement movement,
    OutboxPushFailure failure,
  ) async {
    if (_awaited.any(failure.awaits)) {
      return OutboxDispatchResult.blocked(failure.reason);
    }
    if (failure.isTransient) return OutboxDispatchResult.retry(failure.reason);
    await _sync.refuse(
      movement.id,
      failure.storedCode,
      // Un autre poste l'a déjà annulé : l'élève n'a plus de classe à reprendre.
      restore: failure.storedCode != _alreadyReverted,
    );
    _bus
      ..emit({movement.schoolLevelId})
      ..announce(
        MovementVerdict(
          movementId: movement.id,
          schoolLevelId: movement.schoolLevelId,
          refusal: failure.storedCode,
          schoolId: _currentUser.schoolId,
        ),
      );
    return OutboxDispatchResult.failed(failure.reason);
  }
}
