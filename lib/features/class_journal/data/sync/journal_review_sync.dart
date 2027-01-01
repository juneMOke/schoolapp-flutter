import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/outbox_push_access.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_gesture.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_school_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/features/class_journal/data/local/journal_review_dao.dart';
import 'package:school_app_flutter/features/class_journal/data/sync/journal_review_dto.dart';
import 'package:school_app_flutter/features/course_programme/data/sync/programme_push_failure.dart';

/// Le flux du suivi du journal : un seul curseur par enseignant.
const String kJournalReviewResource = 'academics_journal_suivi';

class JournalReviewApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const JournalReviewApi(this._dio, {required Map<String, dynamic> extras})
    : _extras = extras;

  Options get _options => Options(extra: _extras);

  Future<JournalReviewPageDto> pull(String? cursor, int limit) async {
    final response = await _dio.get<Map<String, dynamic>>(
      AppConstants.syncJournalReviewEndpoint,
      queryParameters: {'cursor': ?cursor, 'limit': limit},
      options: _options,
    );
    return JournalReviewPageDto.fromJson(response.data ?? const {});
  }

  Future<JournalReviewDto?> reply(Map<String, Object?> body) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '${AppConstants.syncJournalReviewEndpoint}/reponses',
      data: body,
      options: _options,
    );
    return JournalReviewDto.tryParse(response.data);
  }

  Future<void> markRead(Map<String, Object?> body) => _dio.post<void>(
    '${AppConstants.syncJournalReviewEndpoint}/lectures',
    data: body,
    options: _options,
  );
}

/// L'envoi d'une réponse, ou d'une lecture. Une réponse refusée reste à
/// l'écran, avec son texte ; une lecture refusée n'a plus d'objet.
class JournalReviewOutboxHandler
    implements OutboxWriteAccess, OutboxSyncHandler {
  final JournalReviewGesture gesture;
  final JournalReviewApi _api;
  final JournalReviewDao _dao;
  final CurrentUserContext _currentUser;
  final Clock _now;

  const JournalReviewOutboxHandler(
    this.gesture, {
    required JournalReviewApi api,
    required JournalReviewDao dao,
    required CurrentUserContext currentUser,
    Clock now = systemClock,
  }) : _api = api,
       _dao = dao,
       _currentUser = currentUser,
       _now = now;

  @override
  String get aggregateType => gesture.type;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kProgrammeWritePushAccess;

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final Map<String, Object?> body;
    try {
      body = jsonDecode(entry.payload) as Map<String, Object?>;
    } catch (e) {
      return OutboxDispatchResult.failed('Payload illisible : $e');
    }
    final hold = outboxForeignSchoolHold(entry, _currentUser.schoolId);
    if (hold != null) return hold;
    final uid = _currentUser.uid;
    final id = body['id'] as String?;
    try {
      switch (gesture) {
        case JournalReviewGesture.reply:
          final kept = await _api.reply(withOutboxAuthor(body, entry));
          await _dao.applyReplyAck(id!, kept, uid: uid, nowMs: _now());
        case JournalReviewGesture.read:
          await _api.markRead(
            withOutboxAuthor({
              'lectures': [
                {'remarqueId': body['remarqueId'], 'lueLe': body['lueLe']},
              ],
            }, entry),
          );
      }
      return const OutboxDispatchResult.acked();
    } on DioException catch (e) {
      final failure = ProgrammePushFailure.of(e);
      if (failure.isPermissionDenied) {
        return const OutboxDispatchResult.permissionDenied();
      }
      if (failure.isTransient) {
        return OutboxDispatchResult.retry(failure.reason);
      }
      if (gesture == JournalReviewGesture.read) {
        return const OutboxDispatchResult.acked();
      }
      await _dao.markReplyRejected(id!, uid);
      return OutboxDispatchResult.failed(failure.reason);
    } catch (e) {
      // Échec LOCAL après un envoi peut-être accusé : le rejeu est idempotent.
      return OutboxDispatchResult.retry(e.toString());
    }
  }
}
