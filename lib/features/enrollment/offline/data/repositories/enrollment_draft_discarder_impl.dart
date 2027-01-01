import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_purge_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_draft_discarder.dart';
import 'package:school_app_flutter/features/student_photo/data/local/student_photo_blobs.dart';

/// Efface le brouillon en base (une transaction), puis libère les octets
/// chiffrés de ses pièces et de sa photo. Un octet orphelin n'est pas grave
/// (il n'est plus lu) : un échec de ce ménage ne fait pas échouer le geste.
class EnrollmentDraftDiscarderImpl implements EnrollmentDraftDiscarder {
  final EnrollmentDraftPurgeDao _dao;
  final EncryptedBlobStore _documents;
  final StudentPhotoBlobs _photos;

  const EnrollmentDraftDiscarderImpl({
    required EnrollmentDraftPurgeDao dao,
    required EncryptedBlobStore documents,
    required StudentPhotoBlobs photos,
  }) : _dao = dao,
       _documents = documents,
       _photos = photos;

  @override
  Future<Either<Failure, bool>> discard(String enrollmentId) async {
    final DraftDiscardOutcome outcome;
    try {
      outcome = await _dao.discardDraft(enrollmentId);
    } catch (e) {
      return Left(StorageFailure('Suppression du brouillon : $e'));
    }
    await _free(outcome);
    return Right(outcome.discarded);
  }

  @override
  Future<Either<Failure, bool>> discardAttached({
    String? enrollmentId,
    required String draftStudentId,
    required String attachedStudentId,
  }) async {
    final DraftDiscardOutcome outcome;
    try {
      outcome = await _dao.discardAttachedDraft(
        enrollmentId: enrollmentId,
        draftStudentId: draftStudentId,
        attachedStudentId: attachedStudentId,
      );
    } catch (e) {
      return Left(StorageFailure('Abandon de la saisie rattachée : $e'));
    }
    await _free(outcome);
    return Right(outcome.droppedFiles);
  }

  Future<void> _free(DraftDiscardOutcome outcome) async {
    try {
      for (final id in outcome.documentIds) {
        await _documents.delete(id);
      }
      final student = outcome.photoStudentId;
      if (student != null) {
        final sha = outcome.pendingPhotoSha256;
        if (sha != null) await _photos.deletePending(student, sha);
        await _photos.deleteCaches(student);
      }
    } catch (_) {
      // Octets orphelins : sans lecteur, sans conséquence.
    }
  }
}
