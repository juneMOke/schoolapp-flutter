import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_dependency_gate.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_push_failure.dart';
import 'package:school_app_flutter/core/offline/outbox_school_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_api.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';

/// Droit de verser ou retirer une pièce jointe d'élève (R10).
const ModuleAccess kStudentDocumentWriteAccess = ModuleAccess([
  Perm.studentDocumentWrite,
]);

/// Sonde de dépendance : l'inscription de l'élève est-elle accusée ?
typedef StudentEnrollmentDependency =
    Future<OutboxDependencyState> Function(
      String studentId,
      String? academicYearId,
    );

/// Handler d'outbox `STUDENT_DOCUMENT` — le versement d'une pièce (R10).
///
/// **Part après le dossier** (Q3) : tant que l'inscription de l'élève n'est
/// pas accusée, la pièce attend (`blocked`) ; elle ne bloque jamais
/// l'inscription. Les octets sont relus dans le magasin chiffré au moment de
/// l'envoi. Contrat : rejeu du même id = 200 ; même id + autres octets = 409
/// `DOCUMENT_ID_CONFLICT` (définitif, malgré le 409) ; 404 élève inconnu =
/// rejouable ; 422 format ou quota = refus rangé sur la pièce.
class StudentDocumentUploadHandler
    implements OutboxWriteAccess, OutboxSyncHandler {
  final StudentDocumentApi _api;
  final StudentDocumentDao _dao;
  final EncryptedBlobStore _store;
  final StudentEnrollmentDependency _dependency;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _extras;
  final Clock _now;

  const StudentDocumentUploadHandler({
    required StudentDocumentApi api,
    required StudentDocumentDao dao,
    required EncryptedBlobStore store,
    required StudentEnrollmentDependency dependency,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> extras,
    Clock now = systemClock,
  }) : _api = api,
       _dao = dao,
       _store = store,
       _dependency = dependency,
       _currentUser = currentUser,
       _extras = extras,
       _now = now;

  static const String bytesLostCode = 'LOCAL_BYTES_LOST';
  static const String idConflictCode = 'DOCUMENT_ID_CONFLICT';

  @override
  String get aggregateType => StudentDocumentDao.uploadType;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) =>
      kStudentDocumentWriteAccess;

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final StudentDocumentUpload? upload;
    try {
      upload = StudentDocumentUpload.tryParse(jsonDecode(entry.payload));
    } catch (e) {
      return OutboxDispatchResult.failed('Payload illisible : $e');
    }
    if (upload == null) {
      return const OutboxDispatchResult.failed('Pièce incomplète');
    }
    final hold = outboxForeignSchoolHold(entry, _currentUser.schoolId);
    if (hold != null) return hold;

    // Retirée entre-temps, ou déjà accusée : rien à envoyer.
    final row = await _dao.find(upload.id);
    if (row == null || row['sync_status'] != StudentDocumentDao.pending) {
      return const OutboxDispatchResult.acked();
    }
    final dependency = await _dependency(
      upload.studentId,
      upload.academicYearId,
    );
    if (dependency != OutboxDependencyState.ready) {
      return const OutboxDispatchResult.blocked(
        'Inscription pas encore accusée',
      );
    }
    final read = await _store.read(upload.id);
    switch (read) {
      case BlobUnavailable():
        return const OutboxDispatchResult.retry('Magasin indisponible');
      case BlobGone():
        const reason = 'Octets de la pièce perdus sur le poste';
        await _dao.markRefused(
          upload.id,
          code: bytesLostCode,
          reason: reason,
          nowMs: _now(),
        );
        return const OutboxDispatchResult.failed(reason);
      case BlobFound(:final blob):
        return _send(upload, blob.bytes);
    }
  }

  Future<OutboxDispatchResult> _send(
    StudentDocumentUpload upload,
    Uint8List bytes,
  ) async {
    try {
      final removedOnServer = await _api.upload(_extras, upload, bytes);
      // Déjà retirée au serveur (rejeu après retrait) : la copie locale se
      // purge, octets compris — le contenu y répond 404 désormais.
      if (removedOnServer) {
        await _dao.forget(upload.id);
        await _store.delete(upload.id);
        return const OutboxDispatchResult.acked();
      }
      // Retirée pendant l'envoi (ligne effacée entre la lecture et
      // l'accusé) : le serveur la garde. On la retire aussitôt — au mieux :
      // un échec ici laisse la pièce au serveur, sans plus de dégât.
      if (await _dao.find(upload.id) == null) {
        try {
          await _api.delete(
            _extras,
            studentId: upload.studentId,
            documentId: upload.id,
          );
        } catch (_) {}
        return const OutboxDispatchResult.acked();
      }
      await _dao.markSynced(upload.id, nowMs: _now());
      return const OutboxDispatchResult.acked();
    } on DioException catch (e) {
      if (isOutboxPermissionDenial(e)) {
        return const OutboxDispatchResult.permissionDenied();
      }
      final failure = OutboxPushFailure.of(e);
      // Élève inconnu : le dossier n'est pas encore arrivé, on rejoue.
      if (failure.status == 404) {
        return OutboxDispatchResult.retry(failure.reason);
      }
      final conflict = failure.detailCode == idConflictCode;
      if (failure.isTransient && !conflict) {
        return OutboxDispatchResult.retry(failure.reason);
      }
      await _dao.markRefused(
        upload.id,
        code: failure.storedCode,
        reason: failure.reason,
        nowMs: _now(),
      );
      return OutboxDispatchResult.failed(failure.reason);
    } catch (e) {
      return OutboxDispatchResult.retry(e.toString());
    }
  }
}

/// Handler d'outbox `STUDENT_DOCUMENT_DELETE` — retirer une pièce déjà au
/// serveur. Idempotent (204, même déjà retirée) ; à l'accusé, la ligne et
/// ses octets s'effacent.
class StudentDocumentDeleteHandler
    implements OutboxWriteAccess, OutboxSyncHandler {
  final StudentDocumentApi _api;
  final StudentDocumentDao _dao;
  final EncryptedBlobStore _store;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _extras;

  const StudentDocumentDeleteHandler({
    required StudentDocumentApi api,
    required StudentDocumentDao dao,
    required EncryptedBlobStore store,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> extras,
  }) : _api = api,
       _dao = dao,
       _store = store,
       _currentUser = currentUser,
       _extras = extras;

  @override
  String get aggregateType => StudentDocumentDao.deleteType;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) =>
      kStudentDocumentWriteAccess;

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final Map<String, dynamic> payload;
    try {
      payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    } catch (e) {
      return OutboxDispatchResult.failed('Payload illisible : $e');
    }
    final hold = outboxForeignSchoolHold(entry, _currentUser.schoolId);
    if (hold != null) return hold;
    final id = payload['id'] as String;
    try {
      await _api.delete(
        _extras,
        studentId: payload['studentId'] as String,
        documentId: id,
      );
    } on DioException catch (e) {
      if (isOutboxPermissionDenial(e)) {
        return const OutboxDispatchResult.permissionDenied();
      }
      final failure = OutboxPushFailure.of(e);
      // Introuvable ou purgée : le retrait a déjà eu lieu.
      if (failure.status != 404 && failure.status != 410) {
        if (failure.isTransient) {
          return OutboxDispatchResult.retry(failure.reason);
        }
        // Refus définitif : la pièce est toujours au serveur — elle revient
        // à l'écran au lieu de rester cachée.
        await _dao.restoreAfterRefusedDelete(
          id,
          code: failure.storedCode,
          reason: failure.reason,
          nowMs: DateTime.now().millisecondsSinceEpoch,
        );
        return OutboxDispatchResult.failed(failure.reason);
      }
    } catch (e) {
      return OutboxDispatchResult.retry(e.toString());
    }
    await _dao.forget(id);
    await _store.delete(id);
    return const OutboxDispatchResult.acked();
  }
}
