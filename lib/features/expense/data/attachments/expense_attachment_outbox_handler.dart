import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_school_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_read.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_api.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_dao.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_payload.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_error_codes.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_push_failure.dart';
import 'package:school_app_flutter/features/expense/data/voucher/expense_voucher_blobs.dart';

/// Handler d'outbox de l'agrégat `EXPENSE_ATTACHMENT` (contrat v2 §2.4).
///
/// Une pièce est un complément : son échec ne marque **jamais** la dépense
/// « à corriger » et ne retient aucun geste. Seule son entrée d'outbox le
/// dit, dans la feuille des envois.
class ExpenseAttachmentOutboxHandler
    implements OutboxWriteAccess, OutboxSyncHandler {
  final ExpenseAttachmentApi _api;
  final ExpenseAttachmentDao _dao;
  final ExpenseVoucherBlobs _blobs;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _extras;
  final Clock _now;

  const ExpenseAttachmentOutboxHandler({
    required ExpenseAttachmentApi api,
    required ExpenseAttachmentDao dao,
    required ExpenseVoucherBlobs blobs,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> extras,
    Clock now = systemClock,
  }) : _api = api,
       _dao = dao,
       _blobs = blobs,
       _currentUser = currentUser,
       _extras = extras,
       _now = now;

  @override
  String get aggregateType => ExpenseAttachmentDao.aggregateType;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kExpenseAttachAccess;

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final ExpenseAttachmentPayload payload;
    try {
      payload = ExpenseAttachmentPayload.fromJson(
        jsonDecode(entry.payload) as Map<String, dynamic>,
      );
    } catch (e) {
      return OutboxDispatchResult.failed('Payload illisible : $e');
    }
    final hold = outboxForeignSchoolHold(entry, _currentUser.schoolId);
    if (hold != null) return hold;

    // La dépense d'abord. En attente sans consommer d'essai : une demande
    // « à corriger » peut attendre des jours.
    final known = await _dao.isKnownByServer(payload.expenseId);
    if (known == null) {
      return const OutboxDispatchResult.failed('Dépense inconnue');
    }
    if (!known) {
      return const OutboxDispatchResult.blocked(
        'La dépense attend encore son envoi',
      );
    }

    final BlobRead read;
    try {
      read = await _blobs.readAttachment(payload.id);
    } catch (e) {
      return OutboxDispatchResult.retry('Pièce illisible : $e');
    }
    return switch (read) {
      BlobUnavailable() => const OutboxDispatchResult.retry(
        'Magasin des pièces indisponible',
      ),
      BlobGone() => const OutboxDispatchResult.failed(
        'La pièce n’est plus sur la tablette',
      ),
      BlobFound(:final blob) => await _send(payload, blob.bytes),
    };
  }

  Future<OutboxDispatchResult> _send(
    ExpenseAttachmentPayload payload,
    Uint8List bytes,
  ) async {
    try {
      final ack = await _api.submit(_extras, payload, bytes);
      await _dao.applyAck(
        payload.expenseId,
        attachments: ack.expense.followUp.attachments,
        nowMs: _now(),
      );
      return const OutboxDispatchResult.acked();
    } on DioException catch (e) {
      if (isOutboxPermissionDenial(e)) {
        return const OutboxDispatchResult.permissionDenied();
      }
      final failure = ExpensePushFailure.of(e);
      // Une route absente (déploiement en cours) n'est pas un refus du fond.
      final routeMissing =
          failure.detailCode == null &&
          (failure.status == 404 || failure.status == 405);
      final notYet =
          failure.detailCode == ExpenseErrorCodes.expenseNotYetSynced;
      return failure.isTransient || routeMissing || notYet
          ? OutboxDispatchResult.retry(failure.reason)
          : OutboxDispatchResult.failed(failure.reason);
    } catch (e) {
      // Échec local après un envoi peut-être accusé : rejouable par `id`.
      return OutboxDispatchResult.retry(e.toString());
    }
  }
}
