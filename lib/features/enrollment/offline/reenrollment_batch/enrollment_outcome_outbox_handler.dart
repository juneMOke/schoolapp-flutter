import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_author.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_push_failure.dart';
import 'package:school_app_flutter/core/offline/outbox_school_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/enrollment_outcome_dao.dart';

/// Handler d'outbox `ENROLLMENT_OUTCOME` : l'issue N-1 posée à la main (R24).
///
/// Contrat : un résultat par ligne, `APPLIED | SUPERSEDED | REJECTED` ; la
/// dernière saisie gagne au serveur sur `recordedAt`. Une réponse 200 solde
/// l'entrée. Un 4xx déterministe efface les gestes (rien n'a été écrit).
class EnrollmentOutcomeOutboxHandler
    implements OutboxWriteAccess, OutboxSyncHandler {
  final Dio _dio;
  final EnrollmentOutcomeDao _dao;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _extras;
  final StreamController<void> _changes;

  EnrollmentOutcomeOutboxHandler({
    required Dio dio,
    required EnrollmentOutcomeDao dao,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> extras,
    required StreamController<void> changes,
  }) : _dio = dio,
       _dao = dao,
       _currentUser = currentUser,
       _extras = extras,
       _changes = changes;

  @override
  String get aggregateType => EnrollmentOutcomeDao.aggregateType;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) =>
      const ModuleAccess([Perm.enrollmentWrite]);

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final Map<String, dynamic> payload;
    try {
      payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    } catch (e) {
      return OutboxDispatchResult.failed('Geste d\'issue illisible : $e');
    }
    final hold =
        outboxForeignSchoolHold(entry, _currentUser.schoolId) ??
        OutboxDispatchResult.blockForeignAuthor(
          payload['authorId'] as String?,
          _currentUser.uid,
        );
    if (hold != null) return hold;
    final lines = (payload['lines'] as List<dynamic>)
        .cast<Map<String, dynamic>>();

    try {
      final response = await _dio.post<Object?>(
        AppConstants.syncEnrollmentOutcomesEndpoint,
        data: {
          'lines': [
            for (final l in lines)
              {
                'enrollmentId': l['enrollmentId'],
                'outcome': l['outcome'],
                'recordedAt': l['recordedAt'],
              },
          ],
          if (payload['authorId'] != null)
            kOutboxAuthorIdKey: payload['authorId'],
        },
        options: Options(extra: _extras),
      );
      final body = response.data;
      final results = body is Map<String, dynamic>
          ? (body['results'] as List<dynamic>? ?? const [])
                .cast<Map<String, dynamic>>()
          : const <Map<String, dynamic>>[];
      await _dao.settle(lines, {
        for (final r in results)
          r['enrollmentId'] as String: r['status'] as String? ?? '',
      });
      _changes.add(null);
      return const OutboxDispatchResult.acked();
    } on DioException catch (e) {
      if (isOutboxPermissionDenial(e)) {
        return const OutboxDispatchResult.permissionDenied();
      }
      final failure = OutboxPushFailure.of(e);
      if (failure.isTransient) {
        return OutboxDispatchResult.retry(failure.reason);
      }
      await _dao.settle(lines, const {});
      _changes.add(null);
      return OutboxDispatchResult.failed(failure.reason);
    } catch (e) {
      return OutboxDispatchResult.retry(e.toString());
    }
  }
}
