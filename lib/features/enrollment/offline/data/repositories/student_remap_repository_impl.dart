import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/review_note.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_student_remap_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/student_remap_repository.dart';

class StudentRemapRepositoryImpl implements StudentRemapRepository {
  final Database _db;
  final Clock _now;
  final SyncEngine? _syncEngine;

  const StudentRemapRepositoryImpl(
    this._db, {
    Clock now = systemClock,
    SyncEngine? syncEngine,
  }) : _now = now,
       _syncEngine = syncEngine;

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
      final outcome = await EnrollmentStudentRemapDao(_db).remap(
        enrollmentId: enrollmentId,
        toStudentId: toStudentId,
        nowMs: _now(),
      );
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
}
