import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_dto.dart';

/// Les échanges des programmes de l'enseignant. Un `304` est une
/// [DioException], comme pour les autres flux.
class TeacherProgrammeSyncApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const TeacherProgrammeSyncApi(
    this._dio, {
    required Map<String, dynamic> extras,
  }) : _extras = extras;

  Future<({TeacherProgrammesDto bundle, String? etag})> pullProgrammes(
    String? ifNoneMatch,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      AppConstants.syncTeacherProgrammesEndpoint,
      options: Options(
        extra: _extras,
        headers: {'If-None-Match': ?ifNoneMatch},
      ),
    );
    return (
      bundle: TeacherProgrammesDto.fromJson(response.data ?? const {}),
      etag: response.headers.value('etag'),
    );
  }

  Future<LeconSuiviPageDto> pullSuivis(
    String coursId,
    String? cursor,
    int limit,
  ) => _page(AppConstants.syncLeconSuivisEndpoint, LeconSuiviPageDto.fromJson, {
    'coursId': coursId,
    'cursor': ?cursor,
    'limit': limit,
  });

  Future<PreparationPageDto> pullPreparations(String? cursor, int limit) =>
      _page(
        AppConstants.syncPreparationsEndpoint,
        PreparationPageDto.fromJson,
        {'cursor': ?cursor, 'limit': limit},
      );

  Future<LeconVersionPageDto> pullVersions(String? cursor, int limit) => _page(
    AppConstants.syncLeconVersionsEndpoint,
    LeconVersionPageDto.fromJson,
    {'cursor': ?cursor, 'limit': limit},
  );

  /// Enregistre un chapitre de l'enseignant ; rend la version retenue.
  Future<ProgrammeChapitreDto> saveChapter(Map<String, Object?> body) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AppConstants.syncProgrammeChapitresEndpoint,
      data: body,
      options: Options(extra: _extras),
    );
    return ProgrammeChapitreDto.parse(response.data?['chapitre']);
  }

  /// Enregistre la préparation d'un chapitre commun ; rend la version
  /// retenue, nulle si l'accusé ne la porte pas.
  Future<PreparationDto?> savePreparation(
    String chapterId,
    Map<String, Object?> body,
  ) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '${AppConstants.syncPreparationsEndpoint}/$chapterId',
      data: body,
      options: Options(extra: _extras),
    );
    return PreparationDto.tryParse(response.data?['preparation']);
  }

  Future<T> _page<T>(
    String path,
    T Function(Map<String, dynamic>) parse,
    Map<String, dynamic> query,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
      options: Options(extra: _extras),
    );
    return parse(response.data ?? const {});
  }
}
