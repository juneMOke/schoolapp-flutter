import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, SyncEngine, systemClock;
import 'package:school_app_flutter/features/academics/data/datasources/offline/suivi/evaluation_gesture_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/suivi/evaluation_gesture_models.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_fiche.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_gesture.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/evaluation_gesture_repository.dart';

class EvaluationGestureRepositoryImpl implements EvaluationGestureRepository {
  final EvaluationGestureLocalDataSource _local;
  final CurrentUserContext? _currentUser;
  final SyncEngine? _syncEngine;
  final Clock _now;

  const EvaluationGestureRepositoryImpl({
    required EvaluationGestureLocalDataSource localDataSource,
    CurrentUserContext? currentUser,
    SyncEngine? syncEngine,
    Clock now = systemClock,
  }) : _local = localDataSource,
       _currentUser = currentUser,
       _syncEngine = syncEngine,
       _now = now;

  @override
  Future<Either<Failure, Unit>> saveFiche(
    String evaluationId,
    EvaluationFiche fiche,
  ) => _write(
    EvaluationGesture.cadre,
    evaluationId,
    EvaluationGestureValues.fiche(fiche),
  );

  @override
  Future<Either<Failure, Unit>> setAnnoncee(
    String evaluationId, {
    required bool annoncee,
  }) => _write(
    EvaluationGesture.annonce,
    evaluationId,
    EvaluationGestureValues.annonce(annoncee: annoncee),
  );

  @override
  Future<Either<Failure, Unit>> dismissRefusal(
    String evaluationId,
    EvaluationGesture gesture,
  ) async {
    try {
      await _local.dismissRefusal(gesture, evaluationId);
      return const Right(unit);
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }

  Future<Either<Failure, Unit>> _write(
    EvaluationGesture gesture,
    String evaluationId,
    Map<String, dynamic> values,
  ) async {
    try {
      final written = await _local.save(
        gesture: gesture,
        evaluationId: evaluationId,
        values: values,
        now: _now(),
        buildOutboxEntry: (clientUpdatedAt) => OutboxEntry(
          id: gesture.outboxId(evaluationId),
          aggregateType: gesture.aggregateType,
          aggregateId: evaluationId,
          operation: OutboxOperation.update,
          payload: EvaluationGesturePushModel(
            evaluationId: evaluationId,
            authorId: _currentUser?.uid,
            clientUpdatedAt: clientUpdatedAt,
            values: values,
          ).toJsonString(),
          createdAt: clientUpdatedAt,
        ),
      );
      if (!written) return const Left(NotFoundFailure());
      final engine = _syncEngine;
      if (engine != null) unawaited(engine.flush());
      return const Right(unit);
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }
}
