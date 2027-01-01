import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/person_name_comparator.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_homeroom_dao.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_lists_api.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_lists_pending_dao.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';

class ClassListsRepositoryImpl implements ClassListsRepository {
  /// La file part par lots : au-delà, le reste attendra une autre demande.
  static const _maxFlushes = 5;

  final ClassListsApi _api;
  final ClassListsPendingDao _pending;
  final ClassHomeroomDao _homeroom;
  final SyncEngine _engine;
  final CurrentUserContext _currentUser;
  final Duration _flushWait;

  const ClassListsRepositoryImpl({
    required ClassListsApi api,
    required ClassListsPendingDao pending,
    required ClassHomeroomDao homeroom,
    required SyncEngine engine,
    required CurrentUserContext currentUser,
    Duration flushWait = const Duration(seconds: 20),
  }) : _api = api,
       _pending = pending,
       _homeroom = homeroom,
       _engine = engine,
       _currentUser = currentUser,
       _flushWait = flushWait;

  @override
  Future<Either<Failure, PrintableDocument>> download(
    ClassListRequest request, {
    ClassListCancel? cancel,
  }) async {
    final Failure? held;
    try {
      held = await _sendQueue(request.classroomIds, cancel);
    } catch (e) {
      return Left(StorageFailure('File des mouvements : $e'));
    }
    if (held != null) return Left(held);
    final token = CancelToken();
    unawaited(cancel?.asked.then((_) => token.cancel()));
    return _online(() => _api.download(request, cancel: token));
  }

  /// Envoie la file ; rend ce qui empêche encore le document, ou rien.
  Future<Failure?> _sendQueue(
    List<String> classroomIds,
    ClassListCancel? cancel,
  ) async {
    final uid = _currentUser.uid;
    final woken = <String, int>{};
    var waiting = await _pending.waitingIn(classroomIds, currentUid: uid);
    var progress = true;
    for (var i = 0; i < _maxFlushes; i++) {
      // Un geste retenu derrière un autre repart dès que celui-ci est passé.
      if (progress) {
        await _pending.wake(waiting.students, currentUid: uid, woken: woken);
      }
      final report = await _engine.flush();
      if (cancel?.isAsked ?? false) return const ClassListCancelledFailure();
      if (report.authBlocked) return const InvalidCredentialsFailure();
      if (report.skipped) await _flushEnds(cancel);
      if (cancel?.isAsked ?? false) return const ClassListCancelledFailure();
      waiting = await _pending.waitingIn(classroomIds, currentUid: uid);
      if (waiting.isEmpty) return null;
      if (report.offline) return const NetworkFailure();
      if (!report.skipped && report.processed == 0) break;
      progress = report.skipped || report.acked > 0;
    }
    return ClassListHeldFailure(
      waiting.students.length,
      foreignClassroomIds: [
        for (final id in classroomIds)
          if (waiting.foreignClassrooms.contains(id)) id,
      ],
    );
  }

  /// Un envoi est déjà en route : attendre sa fin plutôt que d'annoncer un
  /// retard qui n'en est pas un.
  Future<void> _flushEnds(ClassListCancel? cancel) async {
    final ended = Completer<void>();
    final stop = _engine.addFlushCompleteListener(() {
      if (!ended.isCompleted) ended.complete();
    });
    if (_engine.isFlushing) {
      await Future.any([
        ended.future,
        ?cancel?.asked,
      ]).timeout(_flushWait, onTimeout: () {});
    }
    stop();
  }

  /// Un délai dépassé n'est pas une absence de réseau : la demande est partie,
  /// le serveur l'a peut-être traitée.
  static Future<Either<Failure, T>> _online<T>(Future<T> Function() call) =>
      guardOnline(() async {
        try {
          return await call();
        } on DioException catch (e) {
          final failure = switch (e.type) {
            DioExceptionType.cancel => const ClassListCancelledFailure(),
            DioExceptionType.connectionTimeout ||
            DioExceptionType.sendTimeout ||
            DioExceptionType.receiveTimeout => const UncertainOutcomeFailure(),
            // Rompue en route, sans réponse.
            DioExceptionType.unknown
                when e.response == null && e.error is! Failure =>
              const UncertainOutcomeFailure(),
            _ => null,
          };
          throw failure == null ? e : e.copyWith(error: failure);
        }
      });

  @override
  Future<Either<Failure, List<HomeroomCandidate>>> teachers() =>
      _online(() async => (await _api.teachers())..sort(_byName));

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
  ) => _online(() async {
    final saved = await _api.setHomeroomTeacher(classroomId, teacherId);
    try {
      if (saved != null) await _homeroom.apply(saved);
    } catch (_) {
      // Le serveur a enregistré : la descente l'apportera à la tablette.
    }
    return unit;
  });
}
