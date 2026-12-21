import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';
import 'package:school_app_flutter/features/student_photo/data/local/student_photo_write_dao.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Ce qu'un effacement de brouillon a retiré, et les octets chiffrés que
/// l'appelant doit libérer après la transaction.
class DraftDiscardOutcome {
  /// `false` : rien n'a été effacé (déjà parti, synchronisé, ou un versement
  /// le retient).
  final bool discarded;

  /// Ids des pièces jointes effacées (nom de leurs octets).
  final List<String> documentIds;

  /// Élève dont la photo est à libérer ; `null` si aucune photo n'est partie.
  final String? photoStudentId;

  /// Empreinte de la photo en attente, s'il y en avait une.
  final String? pendingPhotoSha256;

  const DraftDiscardOutcome({
    required this.discarded,
    this.documentIds = const [],
    this.photoStudentId,
    this.pendingPhotoSha256,
  });

  static const none = DraftDiscardOutcome(discarded: false);

  /// Des pièces ou une photo sont parties avec la saisie.
  bool get droppedFiles => documentIds.isNotEmpty || photoStudentId != null;
}

/// Les pièces jointes et la photo d'un élève **provisoire** (jamais
/// synchronisé) : effacées, et leurs envois en file acquittés sur place
/// (ils attendaient un élève qui n'existera jamais au serveur).
abstract final class DraftStudentFiles {
  static Future<DraftDiscardOutcome> drop(
    Transaction txn,
    String studentId,
  ) async {
    final outbox = OutboxDao(txn);
    final documents = await txn.query(
      StudentDocumentDao.table,
      columns: const ['id'],
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
    final documentIds = [for (final d in documents) d['id']! as String];
    for (final id in documentIds) {
      await outbox.markAcked(StudentDocumentDao.uploadEntryId(id));
    }
    await txn.delete(
      StudentDocumentDao.table,
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
    final photo = await txn.query(
      StudentPhotoWriteDao.table,
      columns: const ['pending_sha256'],
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
    if (photo.isNotEmpty) {
      await outbox.markAcked(StudentPhotoWriteDao.entryId(studentId));
      await txn.delete(
        StudentPhotoWriteDao.table,
        where: 'student_id = ?',
        whereArgs: [studentId],
      );
    }
    return DraftDiscardOutcome(
      discarded: true,
      documentIds: documentIds,
      photoStudentId: photo.isEmpty ? null : studentId,
      pendingPhotoSha256: photo.isEmpty
          ? null
          : photo.single['pending_sha256'] as String?,
    );
  }
}
