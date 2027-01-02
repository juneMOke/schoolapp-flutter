import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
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

  Future<Either<Failure, T>> _read<T>(
    String path,
    T Function(Object? body) read,
  ) => guardOnline(() async {
    final response = await _dio.get<Object?>(
      path,
      options: Options(extra: _extras),
    );
    return read(response.data);
  });

  @override
  Future<Either<Failure, ClassEvaluations>> classroom(String classroomId) =>
      _read(
        AppConstants.academicsClassEvaluationsEndpoint(classroomId),
        ClassEvaluationsWire.classroom,
      );

  @override
  Future<Either<Failure, CourseEvaluations>> course(String courseId) => _read(
    AppConstants.academicsCourseEvaluationsFollowUpEndpoint(courseId),
    ClassEvaluationsWire.course,
  );

  @override
  Future<Either<Failure, EvaluationSheet>> evaluation(String evaluationId) =>
      _read(
        AppConstants.academicsEvaluationFollowUpEndpoint(evaluationId),
        ClassEvaluationsWire.evaluation,
      );
}
