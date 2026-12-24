import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';

/// Les routes des bulletins, sur Dio. Les PDF reviennent en octets bruts : le
/// dépôt les vérifie (`PdfResponseReader`).
///
/// La liste et les PDF acceptent un `ETag` (`If-None-Match`) : un `304` est
/// rendu comme une réponse, jamais levé — la copie locale fait foi.
class BulletinsApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const BulletinsApi(this._dio, this._extras);

  /// Lance la clôture : 202 et la tâche, jamais l'attente des PDF.
  Future<Response<Object?>> cloturer(Map<String, dynamic> query) =>
      _dio.post<Object?>(
        AppConstants.bulletinsClotureEndpoint,
        queryParameters: query,
        options: Options(extra: _extras),
      );

  Future<Response<Object?>> cloture(String clotureId) => _dio.get<Object?>(
    AppConstants.bulletinsClotureTaskEndpoint.replaceFirst('{id}', clotureId),
    options: Options(extra: _extras),
  );

  Future<Response<Object?>> bulletins(
    Map<String, dynamic> query, {
    String? etag,
  }) => _dio.get<Object?>(
    AppConstants.bulletinsEndpoint,
    queryParameters: query,
    options: Options(
      extra: _extras,
      headers: _ifNoneMatch(etag),
      validateStatus: _okOrNotModified,
    ),
  );

  Future<Response<List<int>>> bulletinPdf(String bulletinId, {String? etag}) =>
      _pdf(
        AppConstants.bulletinPdfEndpoint.replaceFirst('{id}', bulletinId),
        const {},
        etag,
      );

  Future<Response<List<int>>> classePdf(
    Map<String, dynamic> query, {
    String? etag,
  }) => _pdf(AppConstants.bulletinsClassePdfEndpoint, query, etag);

  /// Sans ETag : le provisoire est calculé à l'instant.
  Future<Response<List<int>>> classeProvisoirePdf(Map<String, dynamic> query) =>
      _pdf(AppConstants.bulletinsClasseProvisoirePdfEndpoint, query, null);

  Future<Response<Object?>> preparation(Map<String, dynamic> query) =>
      _dio.get<Object?>(
        AppConstants.bulletinsPreparationEndpoint,
        queryParameters: query,
        options: Options(extra: _extras),
      );

  Future<Response<Object?>> remises(List<String> bulletinIds) =>
      _dio.post<Object?>(
        AppConstants.bulletinsRemisesEndpoint,
        data: {'bulletinIds': bulletinIds},
        options: Options(extra: _extras),
      );

  Future<Response<Object?>> annulerRemises(List<String> bulletinIds) =>
      _dio.post<Object?>(
        AppConstants.bulletinsRemisesAnnulationsEndpoint,
        data: {'bulletinIds': bulletinIds},
        options: Options(extra: _extras),
      );

  Future<Response<Object?>> cours(String bulletinId) => _dio.get<Object?>(
    AppConstants.bulletinCoursEndpoint.replaceFirst('{id}', bulletinId),
    options: Options(extra: _extras),
  );

  Future<Response<Object?>> sansExamen(
    String coursId,
    Map<String, dynamic> body,
  ) => _dio.put<Object?>(
    AppConstants.courseWithoutExamEndpoint.replaceFirst('{coursId}', coursId),
    data: body,
    options: Options(extra: _extras),
  );

  Future<Response<Object?>> editions(String bulletinId) => _dio.get<Object?>(
    AppConstants.bulletinEditionsEndpoint.replaceFirst('{id}', bulletinId),
    options: Options(extra: _extras),
  );

  Future<Response<List<int>>> editionPdf(
    String bulletinId,
    String documentId, {
    String? etag,
  }) => _pdf(
    AppConstants.bulletinEditionPdfEndpoint
        .replaceFirst('{id}', bulletinId)
        .replaceFirst('{documentId}', documentId),
    const {},
    etag,
  );

  Future<Response<List<int>>> _pdf(
    String path,
    Map<String, dynamic> query,
    String? etag,
  ) => _dio.get<List<int>>(
    path,
    queryParameters: query,
    options: Options(
      extra: _extras,
      responseType: ResponseType.bytes,
      headers: {'Accept': AppConstants.pdfAcceptHeader, ..._ifNoneMatch(etag)},
      validateStatus: _okOrNotModified,
      // `studentIds` répété : `studentIds=a&studentIds=b`.
      listFormat: ListFormat.multi,
      // L'assemblage d'une classe se compose en mémoire.
      receiveTimeout: AppConstants.bulletinsClassePdfTimeout,
    ),
  );

  static Map<String, String> _ifNoneMatch(String? etag) =>
      etag == null || etag.isEmpty ? const {} : {'If-None-Match': etag};

  static bool _okOrNotModified(int? status) =>
      status != null && ((status >= 200 && status < 300) || status == 304);
}
