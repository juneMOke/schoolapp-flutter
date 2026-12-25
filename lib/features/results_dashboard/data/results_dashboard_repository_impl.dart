import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/results_dashboard/data/results_copied_reader.dart';
import 'package:school_app_flutter/features/results_dashboard/data/results_dashboard_api.dart';
import 'package:school_app_flutter/features/results_dashboard/data/results_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_closure_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_dashboard_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_filling_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_school_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_school.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/school_leaders.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';

/// La page et le remplissage ont une copie datée ([ResultsCopiedReader]) ;
/// tout le reste demande le réseau. Le fil est lu en entités ici, jamais dans
/// un BLoC (règle 3).
class ResultsDashboardRepositoryImpl implements ResultsDashboardRepository {
  final ResultsDashboardApi _api;
  final ConnectivityService _connectivity;
  final ResultsCopiedReader _copied;

  ResultsDashboardRepositoryImpl({
    required ResultsDashboardApi api,
    required ResultsDashboardCacheDao cache,
    required ConnectivityService connectivity,
    DateTime Function() now = DateTime.now,
  }) : _api = api,
       _connectivity = connectivity,
       _copied = ResultsCopiedReader(
         cache: cache,
         connectivity: connectivity,
         now: now,
       );

  static const _offlineFailure = ResultsCopiedReader.offline;

  @override
  Future<Either<Failure, ResultsDashboard>> dashboard(
    String academicYearId,
    ResultsQuestion question,
  ) => _copied.read(
    academicYearId: academicYearId,
    question: question,
    view: ResultsCachedView.dashboard,
    fetch: _api.dashboard,
    decode: ResultsDashboardWire.dashboard,
    dated: (value, at) => value.cached(at),
  );

  @override
  Future<Either<Failure, ResultsFilling>> filling(
    String academicYearId,
    ResultsQuestion question,
  ) => _copied.read(
    academicYearId: academicYearId,
    question: question,
    view: ResultsCachedView.filling,
    fetch: _api.filling,
    decode: ResultsFillingWire.filling,
    dated: (value, at) => value.cached(at),
  );

  @override
  Future<ResultsDashboard?> lastDashboard(
    String academicYearId,
    ResultsQuestion question,
  ) => _copied.last(
    academicYearId: academicYearId,
    question: question,
    view: ResultsCachedView.dashboard,
    decode: ResultsDashboardWire.dashboard,
    dated: (value, at) => value.cached(at),
  );

  @override
  Future<ResultsFilling?> lastFilling(
    String academicYearId,
    ResultsQuestion question,
  ) => _copied.last(
    academicYearId: academicYearId,
    question: question,
    view: ResultsCachedView.filling,
    decode: ResultsFillingWire.filling,
    dated: (value, at) => value.cached(at),
  );

  @override
  Future<Either<Failure, ResultsClassFilling>> classFilling(
    String classroomId, {
    String? cibleKey,
  }) => _online(
    () async => ResultsFillingWire.classFilling(
      await _api.classFilling(classroomId, {'cibleKey': ?cibleKey}),
    ),
  );

  @override
  Future<Either<Failure, List<ResultsCourseAverage>>> courses(
    String academicYearId,
    ResultsQuestion question,
  ) => _online(
    () async => ResultsSchoolWire.courses(
      await _api.courses(question.toQuery(academicYearId)),
    ),
  );

  @override
  Future<Either<Failure, ResultsReminder>> remind({
    required String classroomId,
    required String cibleKey,
    required String gesteId,
    List<String> teacherIds = const [],
  }) => _online(
    () async => ResultsFillingWire.reminder(
      await _api.remind({
        'gesteId': gesteId,
        'classroomId': classroomId,
        'cibleKey': cibleKey,
        if (teacherIds.isNotEmpty) 'teacherIds': teacherIds,
      }),
    ),
  );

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
  Future<Either<Failure, Unit>> declareWithoutExam(
    ResultsMissingExam exam, {
    String? motif,
  }) => _online(() async {
    final reason = motif?.trim() ?? '';
    await _api.withoutExam(exam.coursId, {
      'periodeScolaireId': exam.periodeScolaireId,
      'sansExamen': true,
      if (reason.isNotEmpty) 'motif': reason,
    });
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> restoreExam(ResultsMissingExam exam) =>
      _online(() async {
        await _api.withoutExam(exam.coursId, {
          'periodeScolaireId': exam.periodeScolaireId,
          'sansExamen': false,
        });
        return unit;
      });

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
