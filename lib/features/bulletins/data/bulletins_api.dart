import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';

/// Les routes des bulletins, sur Dio. Les PDF reviennent en octets bruts : le
/// dépôt les vérifie (`PdfResponseReader`).
class BulletinsApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const BulletinsApi(this._dio, this._extras);

  Future<Object?> cloturer(Map<String, dynamic> query) async {
    final response = await _dio.post<Object?>(
      AppConstants.bulletinsClotureEndpoint,
      queryParameters: query,
      options: Options(
        extra: _extras,
        receiveTimeout: AppConstants.bulletinsClotureTimeout,
      ),
    );
    return response.data;
  }

  Future<Object?> bulletins(Map<String, dynamic> query) async {
    final response = await _dio.get<Object?>(
      AppConstants.bulletinsEndpoint,
      queryParameters: query,
      options: Options(extra: _extras),
    );
    return response.data;
  }

  Future<Response<List<int>>> bulletinPdf(String bulletinId) => _pdf(
    AppConstants.bulletinPdfEndpoint.replaceFirst('{id}', bulletinId),
    const {},
  );

  Future<Response<List<int>>> classePdf(Map<String, dynamic> query) =>
      _pdf(AppConstants.bulletinsClassePdfEndpoint, query);

  Future<Response<List<int>>> _pdf(String path, Map<String, dynamic> query) =>
      _dio.get<List<int>>(
        path,
        queryParameters: query,
        options: Options(
          extra: _extras,
          responseType: ResponseType.bytes,
          headers: {'Accept': AppConstants.pdfAcceptHeader},
          // L'assemblage d'une classe se compose en mémoire.
          receiveTimeout: AppConstants.recouvrementRelanceListTimeout,
        ),
      );
}
