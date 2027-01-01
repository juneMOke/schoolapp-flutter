import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/class_courses/data/class_courses_wire.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/domain/repositories/class_courses_repository.dart';

class ClassCoursesRepositoryImpl implements ClassCoursesRepository {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const ClassCoursesRepositoryImpl({
    required Dio dio,
    required Map<String, dynamic> extras,
  }) : _dio = dio,
       _extras = extras;

  Future<Either<Failure, T>> _call<T>(
    String method,
    String path,
    T Function(Object? body) read, {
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
  Future<Either<Failure, ClassCourses>> courses(String classroomId) => _call(
    'GET',
    AppConstants.academicsClassCoursesEndpoint(classroomId),
    ClassCoursesWire.courses,
  );

  @override
  Future<Either<Failure, List<TeacherChoice>>> teachers(String courseId) =>
      _call(
        'GET',
        AppConstants.academicsCourseTeachersEndpoint(courseId),
        ClassCoursesWire.teachers,
      );

  @override
  Future<Either<Failure, ClassCourse>> assign(
    ClassCourse course, {
    required String? teacherId,
    required int? hours,
  }) => _call(
    'PUT',
    AppConstants.academicsCourseAssignmentEndpoint(course.id),
    ClassCoursesWire.course,
    body: {
      'teacherId': teacherId,
      'weeklyHours': hours,
      'version': course.version,
    },
  );

  @override
  Future<Either<Failure, ClassCourse>> setStopped(
    ClassCourse course, {
    required bool stopped,
  }) => _call(
    'PUT',
    AppConstants.academicsCourseStopEndpoint(course.id),
    ClassCoursesWire.course,
    body: {'arrete': stopped, 'version': course.version},
  );
}
