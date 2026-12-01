import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_push_failure.dart';
import 'package:school_app_flutter/core/offline/outbox_school_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_api.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_dao.dart';

/// Handler d'outbox du lot `REENROLLMENT_BATCH` (R23).
///
/// Contrat : la requête entière ne se rejoue que sur transport, 401, 409 ou
/// 5xx — rien n'est écrit pour une ligne non tranchée, une transaction par
/// ligne. Une réponse 200 **solde** l'entrée ; les lignes `REJECTED` sont
/// définitives et marquées sur l'appareil.
class ReenrollmentBatchOutboxHandler
    implements OutboxWriteAccess, OutboxSyncHandler {
  final ReenrollmentBatchApi _api;
  final ReenrollmentBatchDao _dao;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _extras;

  /// Signale qu'un lot a été tranché : la liste se relit.
  final StreamController<void> _changes;

  ReenrollmentBatchOutboxHandler({
    required ReenrollmentBatchApi api,
    required ReenrollmentBatchDao dao,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> extras,
    required StreamController<void> changes,
  }) : _api = api,
       _dao = dao,
       _currentUser = currentUser,
       _extras = extras,
       _changes = changes;

  @override
  String get aggregateType => ReenrollmentBatchDao.aggregateType;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kEnrollmentSubmitAccess;

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final Map<String, dynamic> payload;
    try {
      payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    } catch (e) {
      return OutboxDispatchResult.failed('Lot illisible : $e');
    }
    final hold =
        outboxForeignSchoolHold(entry, _currentUser.schoolId) ??
        OutboxDispatchResult.blockForeignAuthor(
          payload['authorId'] as String?,
          _currentUser.uid,
        );
    if (hold != null) return hold;

    try {
      final results = await _api.push(_extras, payload);
      await _dao.applyResults(results, batchId: payload['batchId'] as String?);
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
      final batchId = payload['batchId'] as String?;
      if (batchId != null) {
        await _dao.rejectBatch(batchId, failure.storedCode);
        _changes.add(null);
      }
      return OutboxDispatchResult.failed(failure.reason);
    } on FormatException catch (e) {
      return OutboxDispatchResult.retry(e.message);
    } catch (e) {
      return OutboxDispatchResult.retry(e.toString());
    }
  }
}
