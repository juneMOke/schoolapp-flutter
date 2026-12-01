import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_read.dart';
import 'package:school_app_flutter/features/student_photo/data/local/student_photo_blobs.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/review_note.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_student_remap_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/student_remap_repository.dart';

class StudentRemapRepositoryImpl implements StudentRemapRepository {
  final Database _db;
  final Clock _now;
  final SyncEngine? _syncEngine;

  /// Octets de la photo en attente, rangés sous un nom qui porte l'id de
  /// l'élève : ils doivent suivre le rattachement.
  final StudentPhotoBlobs? _photoBlobs;

  const StudentRemapRepositoryImpl(
    this._db, {
    Clock now = systemClock,
    SyncEngine? syncEngine,
    StudentPhotoBlobs? photoBlobs,
  }) : _now = now,
       _syncEngine = syncEngine,
       _photoBlobs = photoBlobs;

  @override
  Future<Either<Failure, List<ReviewNoteItem>>> duplicateMatchesOf(
    String enrollmentId,
  ) async {
    try {
      final rows = await _db.query(
        'enrollments',
        columns: ['review_note'],
        where: 'id = ?',
        whereArgs: [enrollmentId],
        limit: 1,
      );
      if (rows.isEmpty) return const Right([]);
      return Right([
        for (final item in ReviewNote.decode(
          rows.single['review_note'] as String?,
        ))
          if (item.code == ReviewNoteItem.duplicateStudent &&
              item.studentId != null)
            item,
      ]);
    } catch (_) {
      return const Left(StorageFailure('review note unreadable'));
    }
  }

  @override
  Future<Either<Failure, StudentRemapResult>> remap({
    required String enrollmentId,
    required String toStudentId,
  }) async {
    try {
      // La photo en attente est copiée sous le nom du nouvel élève AVANT la
      // réécriture : l'envoi, relancé juste après, doit la trouver.
      final moved = await _copyPendingPhoto(enrollmentId, toStudentId);
      final outcome = await EnrollmentStudentRemapDao(_db).remap(
        enrollmentId: enrollmentId,
        toStudentId: toStudentId,
        nowMs: _now(),
      );
      final blobs = _photoBlobs;
      if (moved != null && blobs != null) {
        if (outcome == StudentRemapOutcome.remapped) {
          await blobs.deletePending(moved.$1, moved.$2);
        } else {
          await blobs.deletePending(toStudentId, moved.$2);
        }
      }
      final result = switch (outcome) {
        StudentRemapOutcome.remapped => StudentRemapResult.remapped,
        StudentRemapOutcome.targetAlreadyEnrolled =>
          StudentRemapResult.targetAlreadyEnrolled,
        StudentRemapOutcome.notFound => StudentRemapResult.notFound,
      };
      if (result == StudentRemapResult.remapped) {
        final engine = _syncEngine;
        if (engine != null) unawaited(engine.flush());
      }
      return Right(result);
    } catch (_) {
      return const Left(StorageFailure('student remap failed'));
    }
  }

  /// Copie la photo en attente de l'élève du dossier vers [toStudentId].
  /// Rend `(ancien élève, empreinte)` si une copie a eu lieu.
  Future<(String, String)?> _copyPendingPhoto(
    String enrollmentId,
    String toStudentId,
  ) async {
    final blobs = _photoBlobs;
    if (blobs == null) return null;
    final rows = await _db.rawQuery(
      'SELECT p.student_id AS student_id, p.pending_sha256 AS sha '
      'FROM enrollments e JOIN student_photos p ON p.student_id = e.student_id '
      'WHERE e.id = ? AND p.pending_sha256 IS NOT NULL LIMIT 1',
      [enrollmentId],
    );
    if (rows.isEmpty) return null;
    final from = rows.single['student_id'] as String;
    final sha = rows.single['sha'] as String;
    final read = await blobs.readPending(from, sha);
    if (read is! BlobFound) return null;
    final written = await blobs.writePending(toStudentId, sha, read.blob.bytes);
    return written ? (from, sha) : null;
  }
}
