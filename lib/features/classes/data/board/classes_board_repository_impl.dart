import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/features/classes/data/board/classes_board_dao.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_past_year_source.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board_repository.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_change_bus.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/data/level_correction_change_bus.dart';
import 'package:school_app_flutter/features/enrollment_suspension/data/enrollment_suspension_change_bus.dart';

class ClassesBoardRepositoryImpl implements ClassesBoardRepository {
  final ClassesBoardDao _dao;
  final ClassesPastYearSource _past;
  final ClassroomMovementChangeBus _movements;
  final EnrollmentSuspensionChangeBus _suspensions;
  final DossierChangeBus _dossiers;
  final LevelCorrectionChangeBus _levels;
  final PullCompletionBus _pulls;
  final CurrentUserContext _currentUser;
  final Clock _now;

  const ClassesBoardRepositoryImpl({
    required ClassesBoardDao dao,
    required ClassesPastYearSource past,
    required ClassroomMovementChangeBus movements,
    required EnrollmentSuspensionChangeBus suspensions,
    required DossierChangeBus dossiers,
    required LevelCorrectionChangeBus levels,
    required PullCompletionBus pulls,
    required CurrentUserContext currentUser,
    Clock now = systemClock,
  }) : _dao = dao,
       _past = past,
       _movements = movements,
       _suspensions = suspensions,
       _dossiers = dossiers,
       _levels = levels,
       _pulls = pulls,
       _currentUser = currentUser,
       _now = now;

  /// Les flux dont la page dépend.
  static const _resources = {
    'classrooms',
    'classroom_members',
    'classroom_transfers',
    'enrollment_referential',
    'enrollment_snapshots',
    'enrollments',
    'academics_cours',
    'sync_tombstones',
  };

  @override
  Stream<void> get changes {
    late final StreamController<void> merged;
    final sources = <StreamSubscription<void>>[];
    void announce(Object? _) => merged.add(null);
    merged = StreamController<void>(
      onListen: () => sources.addAll([
        _movements.stream.listen(announce),
        _suspensions.stream.listen(announce),
        // Un nom, un sexe ou un niveau corrigé au dossier.
        _dossiers.stream.listen(announce),
        _levels.stream.listen(announce),
        _pulls.stream
            .where((updated) => updated.any(_resources.contains))
            .listen(announce),
      ]),
      onCancel: () => Future.wait([for (final s in sources) s.cancel()]),
    );
    return merged.stream;
  }

  @override
  Future<Either<Failure, ClassesBoard>> read(String academicYearId) async {
    try {
      return Right(await _dao.read(academicYearId));
    } catch (e) {
      return Left(StorageFailure('Lecture des classes : $e'));
    }
  }

  @override
  Future<Either<Failure, Set<String>>> ownClassroomIds() async {
    try {
      return Right(await _dao.classroomsTaughtBy(_currentUser.uid ?? ''));
    } catch (e) {
      return Left(StorageFailure('Lecture des cours : $e'));
    }
  }

  @override
  Future<Either<Failure, PastYearBoard>> readPast(String academicYearId) async {
    Failure? failure;
    try {
      await _past.refresh(academicYearId, _now());
    } on DioException catch (e) {
      final mapped = e.error;
      failure = mapped is Failure
          ? mapped
          : ServerFailure(e.message ?? e.toString());
    } catch (e) {
      failure = ServerFailure('Année passée illisible : $e');
    }
    return _kept(academicYearId, failure);
  }

  @override
  Future<Either<Failure, PastYearBoard>> rereadPast(String academicYearId) =>
      _kept(academicYearId, null);

  Future<Either<Failure, PastYearBoard>> _kept(
    String academicYearId,
    Failure? failure,
  ) async {
    try {
      final kept = await _past.read(academicYearId);
      if (kept == null) {
        return Left(failure ?? const StorageFailure('Année introuvable'));
      }
      return Right(
        PastYearBoard(
          board: kept.$1,
          fetchedAt: DateTime.fromMillisecondsSinceEpoch(kept.$2),
          isFresh: failure == null,
        ),
      );
    } catch (e) {
      return Left(StorageFailure('Lecture de l\'année passée : $e'));
    }
  }
}
