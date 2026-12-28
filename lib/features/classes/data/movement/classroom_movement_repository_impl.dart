import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_read_dao.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_write_dao.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement_repository.dart';

class ClassroomMovementRepositoryImpl implements ClassroomMovementRepository {
  final ClassroomMovementReadDao _read;
  final ClassroomMovementWriteDao _write;
  final ClassroomMovementChangeBus _bus;
  final CurrentUserContext _currentUser;
  final IdGenerator _ids;
  final SyncEngine? _syncEngine;
  final Clock _now;

  const ClassroomMovementRepositoryImpl({
    required ClassroomMovementReadDao read,
    required ClassroomMovementWriteDao write,
    required ClassroomMovementChangeBus bus,
    required CurrentUserContext currentUser,
    required IdGenerator ids,
    SyncEngine? syncEngine,
    Clock now = systemClock,
  }) : _read = read,
       _write = write,
       _bus = bus,
       _currentUser = currentUser,
       _ids = ids,
       _syncEngine = syncEngine,
       _now = now;

  @override
  Stream<Set<String>> get changes => _bus.stream;

  @override
  Future<Either<Failure, String>> record({
    required String academicYearId,
    required String schoolLevelId,
    required MovementKind kind,
    required List<MovementLine> lines,
    required MovementAuthor author,
  }) async {
    if (lines.length > ClassroomMovementRepository.maxLines) {
      return const Left(MovementRefusedFailure(MovementRefusal.tooMany));
    }
    return _save(
      academicYearId: academicYearId,
      schoolLevelId: schoolLevelId,
      kind: kind,
      lines: lines,
      author: author,
    );
  }

  @override
  Future<Either<Failure, MovementUndone>> undo(
    String movementId, {
    required MovementAuthor author,
  }) async {
    try {
      final original = await _read.byId(movementId);
      if (original == null ||
          original.kind == MovementKind.undo ||
          original.isReverted ||
          original.isImported ||
          original.syncState == RecordSyncState.failed) {
        return const Left(
          MovementRefusedFailure(MovementRefusal.notReversible),
        );
      }
      if (await _write.discardUnsent(movementId)) {
        _bus.emit({original.schoolLevelId});
        return Right(
          MovementUndone(restored: original.effective.length, kept: 0),
        );
      }
      return await _revert(original, author);
    } catch (e) {
      return Left(StorageFailure('Annulation du mouvement : $e'));
    }
  }

  Future<Either<Failure, MovementUndone>> _revert(
    ClassroomMovement original,
    MovementAuthor author,
  ) async {
    final lines = original.effective.toList(growable: false);
    final age = _now() - original.movedAt.millisecondsSinceEpoch;
    if (lines.any((l) => l.from == null) &&
        age > ClassroomMovementRepository.undoWindow.inMilliseconds) {
      return const Left(MovementRefusedFailure(MovementRefusal.tooLate));
    }
    final moved = await _read.movedSince(original);
    final back = [
      for (final line in lines)
        if (!moved.contains(line.studentId))
          MovementLine(studentId: line.studentId, from: line.to, to: line.from),
    ];
    if (back.isEmpty) {
      return const Left(MovementRefusedFailure(MovementRefusal.movedSince));
    }
    final saved = await _save(
      academicYearId: original.academicYearId,
      schoolLevelId: original.schoolLevelId,
      kind: MovementKind.undo,
      revertsId: original.id,
      lines: back,
      author: author,
    );
    return saved.map(
      (_) => MovementUndone(
        restored: back.length,
        kept: lines.length - back.length,
      ),
    );
  }

  Future<Either<Failure, String>> _save({
    required String academicYearId,
    required String schoolLevelId,
    required MovementKind kind,
    required List<MovementLine> lines,
    required MovementAuthor author,
    String? revertsId,
  }) async {
    final schoolId = _currentUser.schoolId ?? '';
    final authorId = _currentUser.uid;
    if (schoolId.isEmpty || authorId == null) {
      return const Left(AuthFailure('Aucune session pour la répartition'));
    }
    final id = _ids.newId();
    try {
      final kept = await _write.record(
        MovementDraft(
          id: id,
          academicYearId: academicYearId,
          schoolLevelId: schoolLevelId,
          kind: kind,
          revertsId: revertsId,
          lines: lines,
          authorId: authorId,
          authorName: author.name,
          authorRole: author.role,
          schoolId: schoolId,
          nowMs: _now(),
        ),
      );
      if (kept == 0) {
        return const Left(
          MovementRefusedFailure(MovementRefusal.nothingToMove),
        );
      }
    } catch (e) {
      return Left(StorageFailure('Écriture du mouvement : $e'));
    }
    _bus.emit({schoolLevelId});
    final engine = _syncEngine;
    if (engine != null) unawaited(engine.flush());
    return Right(id);
  }

  @override
  Future<Either<Failure, List<ClassroomMovement>>> history({
    required String academicYearId,
    required String schoolLevelId,
  }) async {
    try {
      return Right(
        await _read.ofLevel(
          academicYearId: academicYearId,
          schoolLevelId: schoolLevelId,
        ),
      );
    } catch (e) {
      return Left(StorageFailure('Lecture des mouvements : $e'));
    }
  }
}
