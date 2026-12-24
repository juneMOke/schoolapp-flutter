import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';

/// Les routes de Résultats ▸ Documents, sur Dio.
class ResultDocumentsApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const ResultDocumentsApi(this._dio, this._extras);

  Future<Object?> preview(Map<String, dynamic> query) =>
      _get(AppConstants.resultDocumentsPreviewEndpoint, query);

  Future<Object?> generate(Map<String, dynamic> body) async =>
      (await _dio.post<Object?>(
        AppConstants.resultDocumentsEndpoint,
        data: body,
        options: Options(extra: _extras),
      )).data;

  Future<Object?> document(String id) => _get(
    AppConstants.resultDocumentEndpoint.replaceFirst('{id}', id),
    const {},
  );

  Future<Object?> history(Map<String, dynamic> query) =>
      _get(AppConstants.resultDocumentsEndpoint, query);

  Future<Response<List<int>>> file(String id, int rank) => _dio.get<List<int>>(
    AppConstants.resultDocumentFileEndpoint
        .replaceFirst('{id}', id)
        .replaceFirst('{rang}', '$rank'),
    options: Options(
      extra: _extras,
      responseType: ResponseType.bytes,
      headers: {'Accept': AppConstants.pdfAcceptHeader},
      // Les bulletins de toute l'école se réassemblent à la demande.
      receiveTimeout: AppConstants.bulletinsClassePdfTimeout,
    ),
  );

  Future<Object?> _get(String path, Map<String, dynamic> query) async =>
      (await _dio.get<Object?>(
        path,
        queryParameters: query,
        options: Options(extra: _extras),
      )).data;
}
