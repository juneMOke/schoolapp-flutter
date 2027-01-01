import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/outbox_push_access.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_gesture.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_school_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/features/course_programme/data/sync/programme_push_failure.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/lesson_gesture_outbox.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_chapter_dao.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_chapter_outbox.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_lesson_dao.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_sync_api.dart';

/// Le déroulé commun des envois. L'auteur du geste est le compte
/// connecté : le moteur ne pousse jamais celui d'un autre.
abstract class _TeacherChapterHandler<P>
    implements OutboxWriteAccess, OutboxSyncHandler {
  final TeacherProgrammeSyncApi api;
  final TeacherChapterDao dao;
  final CurrentUserContext _currentUser;
  final Clock now;

  const _TeacherChapterHandler({
    required this.api,
    required this.dao,
    required CurrentUserContext currentUser,
    this.now = systemClock,
  }) : _currentUser = currentUser;

  String? get uid => _currentUser.uid;

  P? parse(Object? json);
  Future<OutboxDispatchResult> send(P payload, OutboxEntry entry);
  Future<OutboxDispatchResult> refused(
    P payload,
    OutboxEntry entry,
    ProgrammePushFailure failure,
  );

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kProgrammeWritePushAccess;

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final P? payload;
    try {
      payload = parse(jsonDecode(entry.payload));
    } catch (e) {
      return OutboxDispatchResult.failed('Payload illisible : $e');
    }
    if (payload == null) {
      return const OutboxDispatchResult.failed('Payload incomplet');
    }
    final hold = outboxForeignSchoolHold(entry, _currentUser.schoolId);
    if (hold != null) return hold;
    try {
      return await send(payload, entry);
    } on DioException catch (e) {
      final failure = ProgrammePushFailure.of(e);
      if (failure.isPermissionDenied) {
        return const OutboxDispatchResult.permissionDenied();
      }
      if (failure.isTransient) {
        return OutboxDispatchResult.retry(failure.reason);
      }
      return refused(payload, entry, failure);
    } catch (e) {
      // Échec LOCAL après un envoi peut-être accusé : le rejeu est idempotent.
      return OutboxDispatchResult.retry(e.toString());
    }
  }
}

/// `PROGRAMME_CHAPITRE` : un chapitre ajouté par l'enseignant. Tout refus se
/// corrige à l'écran — y compris un cours qui ne lui est plus confié : le
/// programme relu ne le propose plus.
class TeacherChapterOutboxHandler
    extends _TeacherChapterHandler<TeacherChapterPayload> {
  const TeacherChapterOutboxHandler({
    required super.api,
    required super.dao,
    required super.currentUser,
    super.now,
  });

  @override
  String get aggregateType => TeacherChapterOutbox.chapterType;

  @override
  TeacherChapterPayload? parse(Object? json) =>
      TeacherChapterPayload.tryParse(json);

  @override
  Future<OutboxDispatchResult> send(
    TeacherChapterPayload payload,
    OutboxEntry entry,
  ) async {
    if (payload.isDeletion) {
      await api.deleteChapter(payload.id, authorId: outboxAuthorOf(entry));
      await dao.applyDeletionAck(payload.id, uid: uid);
      return const OutboxDispatchResult.acked();
    }
    await dao.applyChapterAck(
      await api.saveChapter(withOutboxAuthor(payload.body, entry)),
      uid: uid,
      sentClientUpdatedAt: payload.clientUpdatedAt,
      nowMs: now(),
    );
    return const OutboxDispatchResult.acked();
  }

  @override
  Future<OutboxDispatchResult> refused(
    TeacherChapterPayload payload,
    OutboxEntry entry,
    ProgrammePushFailure failure,
  ) async {
    if (payload.isDeletion) {
      if (failure.isGoneForDelete) {
        await dao.applyDeletionAck(payload.id, uid: uid);
        return const OutboxDispatchResult.acked();
      }
      await dao.restoreDeleted(
        payload.id,
        uid: uid,
        code: failure.storedCode,
        nowMs: now(),
      );
      return OutboxDispatchResult.failed(failure.reason);
    }
    final marked = await dao.markChapterRejected(
      payload.id,
      uid: uid,
      sentClientUpdatedAt: payload.clientUpdatedAt,
      code: failure.storedCode,
      nowMs: now(),
    );
    return !marked && await dao.entryReplaced(entry.id, entry.createdAt)
        ? OutboxDispatchResult.retry(failure.reason)
        : OutboxDispatchResult.failed(failure.reason);
  }
}

/// `CHAPITRE_PREPARATION` : elle attend que le serveur connaisse le chapitre.
class PreparationOutboxHandler
    extends _TeacherChapterHandler<PreparationPayload> {
  const PreparationOutboxHandler({
    required super.api,
    required super.dao,
    required super.currentUser,
    super.now,
  });

  @override
  String get aggregateType => TeacherChapterOutbox.preparationType;

  @override
  PreparationPayload? parse(Object? json) => PreparationPayload.tryParse(json);

  @override
  Future<OutboxDispatchResult> send(
    PreparationPayload payload,
    OutboxEntry entry,
  ) async {
    switch (await dao.isKnown(payload.chapterId, uid: uid)) {
      case null:
        return const OutboxDispatchResult.acked();
      case false:
        return const OutboxDispatchResult.blocked('Chapitre pas encore accusé');
      case true:
        final kept = await api.savePreparation(
          payload.chapterId,
          withOutboxAuthor(payload.body, entry),
        );
        await dao.applyPreparationAck(
          payload.chapterId,
          uid: uid,
          sentClientUpdatedAt: payload.clientUpdatedAt,
          kept: kept,
          nowMs: now(),
        );
        return const OutboxDispatchResult.acked();
    }
  }

  @override
  Future<OutboxDispatchResult> refused(
    PreparationPayload payload,
    OutboxEntry entry,
    ProgrammePushFailure failure,
  ) async {
    if (failure.awaitsChapitre) {
      return OutboxDispatchResult.blocked(failure.reason);
    }
    await dao.markPreparationRejected(
      payload.chapterId,
      uid: uid,
      sentClientUpdatedAt: payload.clientUpdatedAt,
      code: failure.storedCode,
      nowMs: now(),
    );
    return await dao.entryReplaced(entry.id, entry.createdAt)
        ? OutboxDispatchResult.retry(failure.reason)
        : OutboxDispatchResult.failed(failure.reason);
  }
}

/// Un geste sur une leçon ou un objectif : il attend que le serveur connaisse
/// le chapitre, puis pose son état entier.
class LessonGestureOutboxHandler
    extends _TeacherChapterHandler<LessonGesturePayload> {
  final LessonGesture gesture;
  final TeacherLessonDao lessons;

  const LessonGestureOutboxHandler(
    this.gesture, {
    required this.lessons,
    required super.api,
    required super.dao,
    required super.currentUser,
    super.now,
  });

  @override
  String get aggregateType => gesture.type;

  @override
  LessonGesturePayload? parse(Object? json) =>
      LessonGesturePayload.tryParse(json);

  @override
  Future<OutboxDispatchResult> send(
    LessonGesturePayload payload,
    OutboxEntry entry,
  ) async {
    switch (await dao.isKnown(payload.chapterId, uid: uid)) {
      case null:
        return const OutboxDispatchResult.acked();
      case false:
        return const OutboxDispatchResult.blocked('Chapitre pas encore accusé');
      case true:
        final ack = await api.put(
          '${gesture.endpoint}/${payload.target}',
          withOutboxAuthor(payload.body, entry),
        );
        await lessons.applyAck(
          gesture,
          payload,
          uid: uid,
          kept: ack[gesture.ackKey],
          nowMs: now(),
        );
        return const OutboxDispatchResult.acked();
    }
  }

  @override
  Future<OutboxDispatchResult> refused(
    LessonGesturePayload payload,
    OutboxEntry entry,
    ProgrammePushFailure failure,
  ) async {
    if (failure.awaitsChapitre || failure.awaitsLecon) {
      return OutboxDispatchResult.blocked(failure.reason);
    }
    await lessons.markRejected(
      gesture,
      payload,
      uid: uid,
      code: failure.storedCode,
      nowMs: now(),
    );
    return await dao.entryReplaced(entry.id, entry.createdAt)
        ? OutboxDispatchResult.retry(failure.reason)
        : OutboxDispatchResult.failed(failure.reason);
  }
}
