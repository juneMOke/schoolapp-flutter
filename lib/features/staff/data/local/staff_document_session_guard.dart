import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/auth/data/local/auth_local_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_document_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_document_sync_dao.dart';

/// Ce qu'une ouverture de session décide des octets des pièces du personnel.
///
/// Un compte sans `hr.document.read` ne doit pas trouver sur la tablette les
/// pièces d'identité et les diplômes qu'un autre y a ouverts : leurs copies
/// **accusées** sont effacées — le serveur les garde et les rendra à qui a le
/// droit. Une pièce en attente ou refusée n'existe que là : l'effacer la
/// perdrait, elle reste chiffrée jusqu'à son envoi.
///
/// Même règle, sous `hr.attendance.read`, pour les pièces jointes des
/// justifications (un certificat médical).
///
/// Des permissions inconnues (compte jamais revu par le serveur) n'effacent
/// rien : on ne sait pas.
///
/// Ne lève jamais : une hygiène de disque ne fait pas échouer une session.
class StaffDocumentSessionGuard {
  final EncryptedBlobStore _store;
  final StaffDocumentSyncDao _documents;
  final StaffAttendanceDocumentDao _attendanceDocuments;
  final AuthLocalDao _authLocalDao;

  const StaffDocumentSessionGuard({
    required EncryptedBlobStore store,
    required StaffDocumentSyncDao documents,
    required StaffAttendanceDocumentDao attendanceDocuments,
    required AuthLocalDao authLocalDao,
  }) : _store = store,
       _documents = documents,
       _attendanceDocuments = attendanceDocuments,
       _authLocalDao = authLocalDao;

  /// Rend le nombre de pièces accusées dont il ne reste plus de copie.
  Future<int> onSessionOpened() async {
    try {
      final user = await _authLocalDao.getSessionUser();
      final permissions = user?.permissions;
      if (permissions == null) return 0;
      var removed = 0;
      for (final id in [
        if (!permissions.contains(Perm.hrDocumentRead.wire))
          ...await _documents.settledIds(),
        if (!permissions.contains(Perm.hrAttendanceRead.wire))
          ...await _attendanceDocuments.settledIds(),
      ]) {
        if (await _store.delete(id)) removed++;
      }
      return removed;
    } catch (_) {
      return 0;
    }
  }
}
