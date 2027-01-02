import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_writes.dart';
import 'package:school_app_flutter/features/class_evaluations/data/evaluation_writes_wire.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/class_evaluations/data/class_evaluations_wire.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/course_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_sheet.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/repositories/class_evaluations_repository.dart';

class ClassEvaluationsRepositoryImpl implements ClassEvaluationsRepository {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const ClassEvaluationsRepositoryImpl({
    required Dio dio,
    required Map<String, dynamic> extras,
  }) : _dio = dio,
       _extras = extras;

  Future<Either<Failure, T>> _call<T>(
    String path,
    T Function(Object? body) read, {
    String method = 'GET',
    Object? body,
  }) => guardOnline(() async {
    final response = await _dio.request<Object?>(
      path,
      data: body,
      options: Options(method: method, extra: _extras),
    );
    return read(response.data);
  });

  @override
  Future<Either<Failure, ClassEvaluations>> classroom(String classroomId) =>
      _call(
        AppConstants.academicsClassEvaluationsEndpoint(classroomId),
        ClassEvaluationsWire.classroom,
      );

  @override
  Future<Either<Failure, CourseEvaluations>> course(String courseId) => _call(
    AppConstants.academicsCourseEvaluationsFollowUpEndpoint(courseId),
    ClassEvaluationsWire.course,
  );

  @override
  Future<Either<Failure, EvaluationSheet>> evaluation(String evaluationId) =>
      _call(
        AppConstants.academicsEvaluationFollowUpEndpoint(evaluationId),
        ClassEvaluationsWire.evaluation,
      );

  @override
  Future<Either<Failure, EvaluationPreparation>> preparation(
    String courseId, {
    required int semesters,
  }) => _call(
    AppConstants.academicsEvaluationPreparationEndpoint(courseId),
    (body) => EvaluationWritesWire.preparation(body, semesters: semesters),
  );

  @override
  Future<Either<Failure, List<EvaluationSheet>>> create(
    List<NewEvaluation> evaluations,
  ) => _call(
    AppConstants.academicsDirectionEvaluationsEndpoint,
    EvaluationWritesWire.created,
    method: 'POST',
    body: EvaluationWritesWire.creation(evaluations),
  );

  @override
  Future<Either<Failure, EvaluationSheet>> save(
    EvaluationSheet sheet,
    EvaluationChange change,
  ) => _call(
    AppConstants.academicsDirectionEvaluationEndpoint(sheet.line.id),
    ClassEvaluationsWire.evaluation,
    method: 'PUT',
    body: EvaluationWritesWire.change(sheet.version, change),
  );

  @override
  Future<Either<Failure, EvaluationSheet>> announce(
    EvaluationSheet sheet, {
    required bool announced,
  }) => _call(
    AppConstants.academicsDirectionAnnouncementEndpoint(sheet.line.id),
    ClassEvaluationsWire.evaluation,
    method: 'PUT',
    body: {'version': sheet.version, 'annoncee': announced},
  );
}
