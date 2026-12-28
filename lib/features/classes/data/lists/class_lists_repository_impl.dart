import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/person_name_comparator.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_lists_api.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_lists_pending_dao.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';

class ClassListsRepositoryImpl implements ClassListsRepository {
  /// La file part par lots : au-delà, le reste attendra un autre passage.
  static const _maxFlushes = 5;

  final ClassListsApi _api;
  final ClassListsPendingDao _pending;
  final SyncEngine _engine;
  final Duration _flushWait;

  const ClassListsRepositoryImpl({
    required ClassListsApi api,
    required ClassListsPendingDao pending,
    required SyncEngine engine,
    Duration flushWait = const Duration(seconds: 20),
  }) : _api = api,
       _pending = pending,
       _engine = engine,
       _flushWait = flushWait;

  @override
  Future<Either<Failure, PrintableDocument>> download(
    ClassListRequest request,
  ) async {
    final int waiting;
    try {
      waiting = await _sendQueue(request.classroomIds);
    } catch (e) {
      return Left(StorageFailure('File des mouvements : $e'));
    }
    if (waiting > 0) return Left(ClassListHeldFailure(waiting));
    return guardOnline(() => _api.download(request));
  }

  /// Envoie la file et rend ce qui attend encore dans [classroomIds].
  Future<int> _sendQueue(List<String> classroomIds) async {
    var waiting = 0;
    for (var i = 0; i < _maxFlushes; i++) {
      final report = await _engine.flush();
      waiting = await _pending.countIn(classroomIds);
      if (waiting == 0) return 0;
      if (report.skipped) {
        await _flushEnds();
      } else if (report.acked == 0) {
        return waiting;
      }
    }
    return waiting;
  }

  /// Un envoi est déjà en route : attendre sa fin plutôt que d'annoncer un
  /// retard qui n'en est pas un.
  Future<void> _flushEnds() async {
    final ended = Completer<void>();
    final stop = _engine.addFlushCompleteListener(() {
      if (!ended.isCompleted) ended.complete();
    });
    if (_engine.isFlushing) {
      await ended.future.timeout(_flushWait, onTimeout: () {});
    }
    stop();
  }

  @override
  Future<Either<Failure, List<HomeroomCandidate>>> teachers() =>
      guardOnline(() async => (await _api.teachers())..sort(_byName));

  static final Comparator<HomeroomCandidate> _byName = PersonNameComparator.by(
    lastName: (t) => t.lastName,
    surname: (t) => t.surname,
    firstName: (t) => t.firstName,
    id: (t) => t.id,
  );

  @override
  Future<Either<Failure, Unit>> setHomeroomTeacher(
    String classroomId,
    String? teacherId,
  ) => guardOnline(() async {
    await _api.setHomeroomTeacher(classroomId, teacherId);
    return unit;
  });
}
