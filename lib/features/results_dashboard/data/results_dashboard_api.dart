import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/palmares/data/resultats_editions_api.dart';

/// Les routes de `/academics/tableau-de-bord`, sur Dio direct : les réponses
/// gardent leurs en-têtes (`ETag`, `Retry-After`).
///
/// Un `304` est rendu comme une réponse, jamais levé : la copie fait foi.
class ResultsDashboardApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;
  final ResultatsEditionsApi _pdf;

  ResultsDashboardApi(this._dio, this._extras)
    : _pdf = ResultatsEditionsApi(_dio, _extras);

  Future<Response<Object?>> dashboard(
    Map<String, dynamic> query, {
    String? etag,
  }) => _conditional(AppConstants.resultsDashboardEndpoint, query, etag);

  Future<Response<Object?>> filling(
    Map<String, dynamic> query, {
    String? etag,
  }) => _conditional(AppConstants.resultsDashboardFillingEndpoint, query, etag);

  Future<Object?> classFilling(
    String classroomId,
    Map<String, dynamic> query,
  ) => _get(
    AppConstants.resultsDashboardClassFillingEndpoint.replaceFirst(
      '{id}',
      classroomId,
    ),
    query,
  );

  Future<Object?> courses(Map<String, dynamic> query) =>
      _get(AppConstants.resultsDashboardCoursesEndpoint, query);

  Future<Object?> remind(Map<String, dynamic> body) async {
    final response = await _dio.post<Object?>(
      AppConstants.resultsDashboardRemindersEndpoint,
      data: body,
      options: Options(extra: _extras),
    );
    return response.data;
  }

  Future<Response<Object?>> _conditional(
    String path,
    Map<String, dynamic> query,
    String? etag,
  ) => _dio.get<Object?>(
    path,
    queryParameters: query,
    options: Options(
      extra: _extras,
      headers: etag == null || etag.isEmpty
          ? const {}
          : {'If-None-Match': etag},
      validateStatus: (status) =>
          status != null && ((status >= 200 && status < 300) || status == 304),
    ),
  );

  Future<Object?> students(Map<String, dynamic> query) =>
      _get(AppConstants.resultsDashboardStudentsEndpoint, query);

  Future<Object?> closureBoard(Map<String, dynamic> query) =>
      _get(AppConstants.resultsDashboardClosureEndpoint, query);

  /// 202 et la tâche ; l'appelant lit `Retry-After`.
  Future<Response<Object?>> close(Map<String, dynamic> body) =>
      _dio.post<Object?>(
        AppConstants.resultsDashboardCloseEndpoint,
        data: body,
        options: Options(extra: _extras),
      );

  Future<Response<Object?>> task(String taskId) => _dio.get<Object?>(
    AppConstants.resultsDashboardTaskEndpoint.replaceFirst('{id}', taskId),
    options: Options(extra: _extras),
  );

  Future<Object?> reopen(Map<String, dynamic> body) async {
    final response = await _dio.post<Object?>(
      AppConstants.resultsDashboardReopenEndpoint,
      data: body,
      options: Options(
        extra: _extras,
        receiveTimeout: AppConstants.resultsReopenTimeout,
      ),
    );
    return response.data;
  }

  Future<void> withoutExam(String coursId, Map<String, dynamic> body) =>
      _dio.put<Object?>(
        AppConstants.courseWithoutExamEndpoint.replaceFirst(
          '{coursId}',
          coursId,
        ),
        data: body,
        options: Options(extra: _extras),
      );

  Future<Object?> leaders(Map<String, dynamic> query) =>
      _get(AppConstants.resultsDashboardLeadersEndpoint, query);

  /// Le PDF « Palmarès de l'école » (pièce PE), vérifié comme les autres
  /// éditions du module (un portail captif répond 200 en HTML).
  Future<PrintableDocument> leadersPdf(Map<String, dynamic> query) =>
      _pdf.pdfAt(
        AppConstants.resultsDashboardLeadersPdfEndpoint,
        query,
        'palmares-ecole.pdf',
      );

  Future<Object?> _get(String path, Map<String, dynamic> query) async {
    final response = await _dio.get<Object?>(
      path,
      queryParameters: query,
      options: Options(extra: _extras),
    );
    return response.data;
  }
}
