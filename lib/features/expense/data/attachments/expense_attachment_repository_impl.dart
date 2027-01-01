import 'dart:async';
import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/capture/document_capture_policy.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_directory.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_read.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_api.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_dao.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_payload.dart';
import 'package:school_app_flutter/features/expense/data/voucher/expense_voucher_blobs.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_voucher_image.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_attachment_repository.dart';

class ExpenseAttachmentRepositoryImpl implements ExpenseAttachmentRepository {
  final ExpenseAttachmentDao _dao;
  final ExpenseAttachmentApi _api;
  final ExpenseVoucherBlobs _blobs;
  final OutboxDao _outbox;
  final CurrentUserContext _currentUser;
  final IdGenerator _ids;
  final Map<String, dynamic> _extras;
  final SyncEngine? _syncEngine;
  final DateTime Function() _now;

  const ExpenseAttachmentRepositoryImpl({
    required ExpenseAttachmentDao dao,
    required ExpenseAttachmentApi api,
    required ExpenseVoucherBlobs blobs,
    required OutboxDao outbox,
    required CurrentUserContext currentUser,
    required IdGenerator ids,
    required Map<String, dynamic> extras,
    SyncEngine? syncEngine,
    DateTime Function() now = DateTime.now,
  }) : _dao = dao,
       _api = api,
       _blobs = blobs,
       _outbox = outbox,
       _currentUser = currentUser,
       _ids = ids,
       _extras = extras,
       _syncEngine = syncEngine,
       _now = now;

  @override
  Future<Either<Failure, ExpenseAttachment>> attach(
    String expenseId,
    ExpenseAttachmentKind kind,
    CapturedDocument document,
  ) async {
    final schoolId = _currentUser.schoolId ?? '';
    if (schoolId.isEmpty) return const Left(StorageFailure('Aucune école'));
    final authorId = _currentUser.uid;
    if (authorId == null) return const Left(AuthFailure('Aucune session'));
    const policy = DocumentCapturePolicy.expenseAttachment;
    if (document.bytes.isEmpty ||
        document.bytes.length > policy.maxBytes ||
        !policy.acceptedTypes.contains(document.mimeType)) {
      return const Left(ValidationFailure('Pièce refusée'));
    }
    final payload = ExpenseAttachmentPayload(
      id: _ids.newId(),
      expenseId: expenseId,
      kind: kind,
      contentType: document.mimeType.value,
      sizeBytes: document.bytes.length,
      authorId: authorId,
    );
    try {
      // Les octets d'abord : une entrée sans eux ne partirait jamais.
      if (!await _blobs.writeAttachment(payload.id, document.bytes)) {
        return const Left(StorageFailure('Pièce non scellée'));
      }
      try {
        await _outbox.enqueue(
          OutboxEntry(
            id: ExpenseAttachmentDao.entryId(payload.id),
            aggregateType: ExpenseAttachmentDao.aggregateType,
            aggregateId: expenseId,
            operation: OutboxOperation.create,
            payload: jsonEncode(payload.toJson()),
            schoolId: schoolId,
            createdAt: _now().millisecondsSinceEpoch,
          ),
        );
      } catch (_) {
        await _blobs.deleteAttachment(payload.id);
        rethrow;
      }
    } catch (e) {
      return Left(StorageFailure('Pièce non enregistrée : $e'));
    }
    final engine = _syncEngine;
    if (engine != null) unawaited(engine.flush());
    return Right(payload.toEntity());
  }

  @override
  Future<List<ExpenseAttachment>> of(Expense expense) async {
    List<ExpenseAttachment> pending;
    try {
      pending = await _dao.pendingOf(expense.id);
    } catch (_) {
      pending = const [];
    }
    return [
      for (final kind in ExpenseAttachmentKind.values)
        ?_ofKind(pending, kind) ?? _ofKind(expense.attachments, kind),
    ];
  }

  static ExpenseAttachment? _ofKind(
    List<ExpenseAttachment> list,
    ExpenseAttachmentKind kind,
  ) => list.where((a) => a.kind == kind).firstOrNull;

  @override
  Future<Either<Failure, ExpenseVoucherImage?>> open(
    String expenseId,
    ExpenseAttachment attachment,
  ) async {
    final blobId = ExpenseVoucherBlobs.attachmentIdOf(attachment.id);
    if (!BlobDirectory.isSafeId(blobId)) return const Right(null);
    try {
      final local = await _blobs.readAttachment(attachment.id);
      if (local case BlobFound(:final blob)) {
        return Right(
          ExpenseVoucherImage(
            bytes: blob.bytes,
            contentType: attachment.contentType,
          ),
        );
      }
      final download = await _api.download(
        _extras,
        expenseId: expenseId,
        attachmentId: attachment.id,
      );
      if (download.bytes.isEmpty) return const Right(null);
      await _blobs.writeAttachment(attachment.id, download.bytes);
      return Right(
        ExpenseVoucherImage(
          bytes: download.bytes,
          contentType: download.contentType.isEmpty
              ? attachment.contentType
              : download.contentType,
        ),
      );
    } on DioException catch (e) {
      return switch (e.response?.statusCode) {
        404 => const Right(null),
        null => const Left(NetworkFailure()),
        401 => const Left(AuthFailure('Session expirée')),
        403 => const Left(UnauthorizedFailure()),
        _ => const Left(ServerFailure()),
      };
    } catch (e) {
      return Left(StorageFailure('Lecture de la pièce : $e'));
    }
  }
}
