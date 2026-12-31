import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/school_programmes/data/school_programmes_wire.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/untreated_lesson.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';

class SchoolProgrammesRepositoryImpl implements SchoolProgrammesRepository {
  static const _root = AppConstants.academicsProgrammesEndpoint;

  final Dio _dio;
  final Map<String, dynamic> _extras;

  const SchoolProgrammesRepositoryImpl({
    required Dio dio,
    required Map<String, dynamic> extras,
  }) : _dio = dio,
       _extras = extras;

  Future<Either<Failure, T>> _call<T>(
    String method,
    String path,
    T Function(Object? body) read, {
    Map<String, Object?> query = const {},
    Object? body,
  }) => guardOnline(() async {
    final response = await _dio.request<Object?>(
      path,
      queryParameters: {
        for (final MapEntry(:key, :value) in query.entries) key: ?value,
      },
      data: body,
      options: Options(method: method, extra: _extras),
    );
    return read(response.data);
  });

  @override
  Future<Either<Failure, ProgrammesOverview>> overview({
    required String academicYearId,
    String? levelId,
  }) => _call(
    'GET',
    _root,
    SchoolProgrammesWire.overview,
    query: {'academicYearId': academicYearId, 'schoolLevelId': levelId},
  );

  @override
  Future<Either<Failure, ProgrammeDetail>> detail(String programmeId) =>
      _call('GET', '$_root/$programmeId', SchoolProgrammesWire.detail);

  @override
  Future<Either<Failure, List<OrderChange>>> changes(String programmeId) =>
      _call(
        'GET',
        '$_root/$programmeId/changements',
        SchoolProgrammesWire.changes,
      );

  @override
  Future<Either<Failure, UntreatedLessons>> untreated({
    required String academicYearId,
    required String levelId,
  }) => _call(
    'GET',
    '$_root/lecons-non-traitees',
    SchoolProgrammesWire.untreated,
    query: {'academicYearId': academicYearId, 'schoolLevelId': levelId},
  );

  @override
  Future<Either<Failure, ProgrammeDetail>> saveChapter(
    ProgrammeDetail programme, {
    String? chapterId,
    required ChapterDraft draft,
  }) {
    final chapters = '$_root/${programme.id}/chapitres';
    return _call(
      chapterId == null ? 'POST' : 'PUT',
      chapterId == null ? chapters : '$chapters/$chapterId',
      SchoolProgrammesWire.detail,
      body: SchoolProgrammesWire.chapterBody(programme.revision, draft),
    );
  }

  @override
  Future<Either<Failure, ProgrammeDetail>> deleteChapter(
    ProgrammeDetail programme,
    String chapterId,
  ) => _call(
    'DELETE',
    '$_root/${programme.id}/chapitres/$chapterId',
    SchoolProgrammesWire.detail,
    query: {'revision': programme.revision},
  );

  @override
  Future<Either<Failure, ProgrammeDetail>> adoptChapter(
    ProgrammeDetail programme,
    String chapterId,
  ) => _call(
    'POST',
    '$_root/${programme.id}/chapitres/$chapterId/adoption',
    SchoolProgrammesWire.detail,
    body: {'revision': programme.revision},
  );

  @override
  Future<Either<Failure, ProgrammeDetail>> saveOrder(
    ProgrammeDetail programme, {
    required List<({String id, String? periodId})> chapters,
    String? message,
  }) => _call(
    'PUT',
    '$_root/${programme.id}/ordre',
    SchoolProgrammesWire.detail,
    body: {
      'revision': programme.revision,
      'chapitres': [
        for (final c in chapters) {'id': c.id, 'sousPeriodeId': c.periodId},
      ],
      'message': message,
    },
  );

  @override
  Future<Either<Failure, UntreatedLesson>> decide(
    UntreatedLesson lesson,
    UntreatedDecision decision, {
    String? message,
  }) => _call(
    'PUT',
    '$_root/lecons-non-traitees/${lesson.lessonId}/${lesson.courseId}',
    SchoolProgrammesWire.untreatedLesson,
    body: {'decision': decision.wire, 'message': message},
  );
}
