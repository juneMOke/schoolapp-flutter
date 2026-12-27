import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_school_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_document_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_document_local_model.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_document_api.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_document_dto.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_outbox_dispatch.dart';

/// Handler d'outbox de l'agrégat `STAFF_ATTENDANCE_DOCUMENT` — joindre ou
/// retirer la pièce d'une justification.
///
/// **Après le pointage justifié** : tant qu'il n'est pas accusé, la pièce
/// attend (`blocked`). Une justification retirée entre-temps emporte sa pièce,
/// comme au serveur : le dépôt devient sans objet.
class StaffAttendanceDocumentOutboxHandler
    implements OutboxWriteAccess, OutboxSyncHandler {
  final StaffAttendanceDocumentApi _api;
  final StaffAttendanceDocumentDao _dao;
  final StaffAttendanceDao _records;
  final EncryptedBlobStore _store;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _extras;
  final Clock _now;

  const StaffAttendanceDocumentOutboxHandler({
    required StaffAttendanceDocumentApi api,
    required StaffAttendanceDocumentDao dao,
    required StaffAttendanceDao records,
    required EncryptedBlobStore store,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> extras,
    Clock now = systemClock,
  }) : _api = api,
       _dao = dao,
       _records = records,
       _store = store,
       _currentUser = currentUser,
       _extras = extras,
       _now = now;

  /// Le refus rangé quand les octets ne sont plus sur le poste.
  static const String bytesLostCode = 'LOCAL_BYTES_LOST';

  @override
  String get aggregateType => StaffAttendanceDocumentDao.aggregateType;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) =>
      kStaffAttendanceWriteAccess;

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final gesture = StaffOutboxDispatch.decode(
      entry.payload,
      StaffAttendanceDocumentGestureDto.tryParse,
    );
    if (gesture == null) {
      return const OutboxDispatchResult.failed('Payload de pièce illisible');
    }
    final hold = outboxForeignSchoolHold(entry, _currentUser.schoolId);
    if (hold != null) return hold;
    final row = await _dao.find(gesture.id);
    if (row == null) return const OutboxDispatchResult.acked();
    return gesture.removal
        ? _remove(gesture, row)
        : _attach(entry, gesture, row);
  }

  Future<OutboxDispatchResult> _attach(
    OutboxEntry entry,
    StaffAttendanceDocumentGestureDto gesture,
    StaffAttendanceDocumentLocalModel row,
  ) async {
    // Déjà accusée (réponse perdue, puis la descente l'a rangée).
    if (row.syncState == RecordSyncState.synced) {
      return const OutboxDispatchResult.acked();
    }
    final record = await _records.find(gesture.attendanceId);
    if (record != null) {
      if (record.row['justification_reason'] == null) {
        // Un autre poste a retiré le motif avant le dépôt : c'est le seul
        // exemplaire, il reste ici, à remettre.
        if (!await _dao.keepWithdrawn(gesture.id, nowMs: _now())) {
          await _forget(gesture.id);
        }
        return const OutboxDispatchResult.acked();
      }
      if (record.syncState != RecordSyncState.synced) {
        return const OutboxDispatchResult.blocked('Pointage pas encore accusé');
      }
    }
    switch (await _store.read(gesture.id)) {
      case BlobUnavailable():
        return const OutboxDispatchResult.retry('Magasin indisponible');
      case BlobGone():
        const reason = 'Octets de la pièce perdus sur le poste';
        await _dao.markRejected(
          gesture.id,
          code: bytesLostCode,
          reason: reason,
          nowMs: _now(),
        );
        return const OutboxDispatchResult.failed(reason);
      case BlobFound(:final blob):
        return StaffOutboxDispatch.push(
          send: () async {
            final ack = await _api.upload(
              _extras,
              gesture,
              blob.bytes,
              mimeType: row.mimeType,
              fileName: row.fileName,
            );
            final replaced = await _dao.applyAck(
              ack,
              schoolId: entry.schoolId ?? '',
              nowMs: _now(),
            );
            for (final id in replaced) {
              await _store.delete(id);
            }
          },
          reject: (failure) async {
            await _dao.markRejected(
              gesture.id,
              code: failure.storedCode,
              reason: failure.reason,
              nowMs: _now(),
            );
            return true;
          },
        );
    }
  }

  Future<OutboxDispatchResult> _remove(
    StaffAttendanceDocumentGestureDto gesture,
    StaffAttendanceDocumentLocalModel row,
  ) => StaffOutboxDispatch.push(
    send: () async {
      try {
        await _api.remove(_extras, gesture);
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        // Inconnue du serveur, ou jamais accusée : rien à y retirer.
        if (status != 404 && (status != 422 || row.isKnownToServer)) rethrow;
      }
      await _forget(gesture.id);
    },
    onTombstone: () => _forget(gesture.id),
    // Mois clos entre-temps : la pièce est toujours au serveur.
    reject: (failure) async {
      await _dao.restore(gesture.id, nowMs: _now());
      return true;
    },
  );

  Future<void> _forget(String id) async {
    await _dao.delete(id);
    await _store.delete(id);
  }
}
