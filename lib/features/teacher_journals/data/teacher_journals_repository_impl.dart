import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/teacher_journals/data/teacher_journals_wire.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/repositories/teacher_journals_repository.dart';

class TeacherJournalsRepositoryImpl implements TeacherJournalsRepository {
  static const _root = AppConstants.academicsTeacherJournalsEndpoint;

  final Dio _dio;
  final Map<String, dynamic> _extras;

  const TeacherJournalsRepositoryImpl({
    required Dio dio,
    required Map<String, dynamic> extras,
  }) : _dio = dio,
       _extras = extras;

  Future<Either<Failure, T>> _call<T>(
    String method,
    String path,
    T Function(Object? body) read, {
    Map<String, Object> query = const {},
  }) => guardOnline(() async {
    final response = await _dio.request<Object?>(
      path,
      queryParameters: query,
      options: Options(method: method, extra: _extras),
    );
    return read(response.data);
  });

  @override
  Future<Either<Failure, TeacherJournalsWeek>> week({DateTime? monday}) =>
      _call(
        'GET',
        _root,
        TeacherJournalsWire.week,
        query: {
          if (monday != null) 'semaine': TeacherJournalsWire.dayParam(monday),
        },
      );

  @override
  Future<Either<Failure, JournalGesture>> sign(
    String teacherId,
    DateTime day,
  ) => _call('PUT', _visa(teacherId, day), TeacherJournalsWire.gesture);

  @override
  Future<Either<Failure, Unit>> unsign(String teacherId, DateTime day) =>
      _call('DELETE', _visa(teacherId, day), (_) => unit);

  static String _visa(String teacherId, DateTime day) =>
      '$_root/$teacherId/visas/${TeacherJournalsWire.dayParam(day)}';
}
