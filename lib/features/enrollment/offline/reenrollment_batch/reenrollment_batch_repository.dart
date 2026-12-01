import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/enrollment_outcome_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_line.dart';

/// Réinscription d'une classe (R23) : écrire le lot hors ligne, lire sa
/// superposition, être prévenu quand le serveur l'a tranché.
abstract class ReenrollmentBatchRepository {
  /// Rend le nombre de lignes effectivement mises en file.
  Future<Either<Failure, int>> reenroll(
    List<ReenrollmentBatchLine> lines, {
    required String targetAcademicYearId,
  });

  Future<Either<Failure, Map<String, ReenrollmentBatchLine>>> linesOfStudents(
    Iterable<String> studentIds, {
    required String academicYearId,
  });

  /// Pose (ou lève) l'issue N-1 « ajourné » d'élèves (R24), hors ligne.
  Future<Either<Failure, Unit>> recordOutcomes(
    List<EnrollmentOutcomeGesture> gestures,
  );

  /// Émet quand un lot a été tranché (ou refusé en entier).
  Stream<void> get changes;
}

class ReenrollmentBatchRepositoryImpl implements ReenrollmentBatchRepository {
  final ReenrollmentBatchDao _dao;
  final IdGenerator _ids;
  final CurrentUserContext _currentUser;
  final Clock _now;
  final StreamController<void> _changes;
  final SyncEngine? _syncEngine;
  final EnrollmentOutcomeDao? _outcomeDao;

  ReenrollmentBatchRepositoryImpl({
    required ReenrollmentBatchDao dao,
    required IdGenerator ids,
    required CurrentUserContext currentUser,
    required Clock now,
    required StreamController<void> changes,
    SyncEngine? syncEngine,
    EnrollmentOutcomeDao? outcomeDao,
  }) : _syncEngine = syncEngine,
       _outcomeDao = outcomeDao,
       _dao = dao,
       _ids = ids,
       _currentUser = currentUser,
       _now = now,
       _changes = changes;

  @override
  Future<Either<Failure, int>> reenroll(
    List<ReenrollmentBatchLine> lines, {
    required String targetAcademicYearId,
  }) async {
    try {
      final kept = await _dao.enqueue(
        lines,
        newBatchId: _ids.newId,
        targetAcademicYearId: targetAcademicYearId,
        schoolId: _currentUser.schoolId ?? '',
        authorId: _currentUser.uid,
        nowMs: _now(),
      );
      _changes.add(null);
      // Le lot part dès que le réseau le permet, sans attendre le cycle.
      final engine = _syncEngine;
      if (engine != null) unawaited(engine.flush());
      return Right(kept.length);
    } catch (_) {
      return const Left(StorageFailure('reenrollment batch not saved'));
    }
  }

  @override
  Future<Either<Failure, Map<String, ReenrollmentBatchLine>>> linesOfStudents(
    Iterable<String> studentIds, {
    required String academicYearId,
  }) async {
    try {
      return Right(
        await _dao.linesOfStudents(studentIds, academicYearId: academicYearId),
      );
    } catch (_) {
      return const Left(StorageFailure('reenrollment batch unreadable'));
    }
  }

  @override
  Future<Either<Failure, Unit>> recordOutcomes(
    List<EnrollmentOutcomeGesture> gestures,
  ) async {
    final dao = _outcomeDao;
    if (dao == null || gestures.isEmpty) return const Right(unit);
    try {
      final nowMs = _now();
      await dao.record(
        gestures,
        entryId: _ids.newId(),
        schoolId: _currentUser.schoolId ?? '',
        authorId: _currentUser.uid,
        recordedAt: DateTime.fromMillisecondsSinceEpoch(
          nowMs,
          isUtc: true,
        ).toIso8601String(),
        nowMs: nowMs,
      );
      _changes.add(null);
      final engine = _syncEngine;
      if (engine != null) unawaited(engine.flush());
      return const Right(unit);
    } catch (_) {
      return const Left(StorageFailure('outcome gesture not saved'));
    }
  }

  @override
  Stream<void> get changes => _changes.stream;
}

/// Pose ou lève « ajourné » (R24).
class RecordEnrollmentOutcomesUseCase {
  final ReenrollmentBatchRepository _repository;

  const RecordEnrollmentOutcomesUseCase(this._repository);

  Future<Either<Failure, Unit>> call(List<EnrollmentOutcomeGesture> gestures) =>
      _repository.recordOutcomes(gestures);
}

/// Met une classe en file de réinscription.
class ReenrollClassUseCase {
  final ReenrollmentBatchRepository _repository;

  const ReenrollClassUseCase(this._repository);

  Future<Either<Failure, int>> call(
    List<ReenrollmentBatchLine> lines, {
    required String targetAcademicYearId,
  }) => _repository.reenroll(lines, targetAcademicYearId: targetAcademicYearId);
}
