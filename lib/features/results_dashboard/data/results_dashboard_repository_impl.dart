import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/results_dashboard/data/results_dashboard_api.dart';
import 'package:school_app_flutter/features/results_dashboard/data/results_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_closure_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_dashboard_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_wire_read.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/school_leaders.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';

/// Le serveur d'abord. La page seule a une copie : `304` la reprend, une
/// coupure l'affiche **datée** — pour la même question seulement.
///
/// Un 401, un 403, un 422 ou un 500 ne se replient jamais sur la copie : un
/// droit retiré doit se voir retiré, et une panne serveur n'est pas une
/// coupure. Le fil est lu en entités ici, jamais dans un BLoC (règle 3).
class ResultsDashboardRepositoryImpl implements ResultsDashboardRepository {
  final ResultsDashboardApi _api;
  final ResultsDashboardCacheDao _cache;
  final ConnectivityService _connectivity;
  final DateTime Function() _now;

  ResultsDashboardRepositoryImpl({
    required ResultsDashboardApi api,
    required ResultsDashboardCacheDao cache,
    required ConnectivityService connectivity,
    DateTime Function() now = DateTime.now,
  }) : _api = api,
       _cache = cache,
       _connectivity = connectivity,
       _now = now;

  static const _offlineFailure = NetworkFailure('Aucune connexion.');

  @override
  Future<Either<Failure, ResultsDashboard>> dashboard(
    String academicYearId,
    ResultsQuestion question,
  ) async {
    ResultsCachedPayload? copy;
    try {
      copy = await _cache.read(
        academicYearId: academicYearId,
        question: question,
      );
    } catch (_) {
      copy = null; // Une copie illisible ne vaut pas mieux que pas de copie.
    }

    Either<Failure, ResultsDashboard> fromCopy(Failure failure) {
      if (copy == null) return Left(failure);
      try {
        return Right(
          ResultsDashboardWire.dashboard(copy.payload).cached(copy.fetchedAt),
        );
      } catch (_) {
        return Left(failure);
      }
    }

    // Pré-garde, pas verdict : la radio « up » ne prouve pas la joignabilité.
    if (!await _connectivity.isOnline()) return fromCopy(_offlineFailure);

    final Response<Object?> response;
    try {
      response = await _api.dashboard(
        question.toQuery(academicYearId),
        etag: copy?.etag,
      );
    } on DioException catch (e) {
      if (e.error is NetworkFailure || e.response == null) {
        return fromCopy(_offlineFailure);
      }
      return Left(ApiErrorParser.failureOf(e));
    } catch (_) {
      return const Left(ServerFailure('Tableau de bord illisible.'));
    }

    if (response.statusCode == 304 && copy != null) {
      try {
        final value = ResultsDashboardWire.dashboard(copy.payload);
        await _cache.touch(
          academicYearId: academicYearId,
          question: question,
          fetchedAt: _now(),
        );
        return Right(value);
      } catch (_) {
        return const Left(ServerFailure('Tableau de bord illisible.'));
      }
    }

    final ResultsDashboard value;
    final WireJson json;
    try {
      json = ResultsWireRead.map(response.data);
      value = ResultsDashboardWire.dashboard(json);
    } catch (_) {
      // Réponse illisible : « erreur » plutôt qu'une page à zéro.
      return const Left(ServerFailure('Tableau de bord illisible.'));
    }
    try {
      await _cache.write(
        academicYearId: academicYearId,
        question: question,
        payload: json,
        etag: response.headers.value('etag'),
        fetchedAt: _now(),
      );
    } catch (_) {
      // La réponse est en main : une écriture de copie qui bronche ne la
      // fait pas perdre.
    }
    return Right(value);
  }

  @override
  Future<Either<Failure, ResultsStudentsPage>> students(
    String academicYearId,
    ResultsQuestion question,
    ResultsStudentFilter filter, {
    required int page,
    required int size,
  }) => _online(
    () async => ResultsClosureWire.students(
      await _api.students({
        ...question.toQuery(academicYearId),
        'filtre': filter.wire,
        'page': page,
        'size': size,
      }),
    ),
  );

  @override
  Future<Either<Failure, ResultsClosureBoard>> closureBoard(
    String academicYearId,
  ) => _online(
    () async => ResultsClosureWire.board(
      await _api.closureBoard({'academicYearId': academicYearId}),
    ),
  );

  @override
  Future<Either<Failure, ResultsClosureTask>> close({
    required String academicYearId,
    required String cibleKey,
    required int elevesSansNoteVus,
    required String gesteId,
  }) => _online(() async {
    final response = await _api.close({
      'academicYearId': academicYearId,
      'cibleKey': cibleKey,
      'elevesSansNoteVus': elevesSansNoteVus,
      'gesteId': gesteId,
    });
    return ResultsClosureWire.task(
      response.data,
      retryAfter: ApiErrorParser.retryAfterOf(response),
    );
  });

  @override
  Future<Either<Failure, ResultsClosureTask>> closureTask(String taskId) =>
      _online(() async {
        final response = await _api.task(taskId);
        return ResultsClosureWire.task(
          response.data,
          retryAfter: ApiErrorParser.retryAfterOf(response),
        );
      });

  @override
  Future<Either<Failure, ResultsClosureLine>> reopen({
    required String academicYearId,
    required String cibleKey,
    required String motif,
    required String gesteId,
  }) => _online(
    () async => ResultsClosureWire.line(
      await _api.reopen({
        'academicYearId': academicYearId,
        'cibleKey': cibleKey,
        'motif': motif.trim(),
        'gesteId': gesteId,
      }),
    ),
  );

  @override
  Future<Either<Failure, SchoolLeaders>> leaders(
    String academicYearId,
    String cibleKey,
  ) => _online(
    () async => ResultsClosureWire.leaders(
      await _api.leaders({
        'academicYearId': academicYearId,
        'cibleKey': cibleKey,
      }),
    ),
  );

  @override
  Future<Either<Failure, PrintableDocument>> leadersPdf(
    String academicYearId,
    String cibleKey,
  ) => _online(
    () => _api.leadersPdf({
      'academicYearId': academicYearId,
      'cibleKey': cibleKey,
    }),
  );

  /// Sans réseau, on ne tente rien : la tablette attendrait le délai HTTP.
  /// Une réponse illisible (`FormatException`) devient un échec serveur.
  Future<Either<Failure, T>> _online<T>(Future<T> Function() call) async {
    if (!await _connectivity.isOnline()) return const Left(_offlineFailure);
    return guardOnline(call);
  }
}
