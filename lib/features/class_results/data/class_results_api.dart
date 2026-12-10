import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_documents.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/palmares/data/resultats_editions_api.dart';
import 'package:school_app_flutter/features/recouvrement/data/export_bytes_guard.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';

/// Les routes de `/academics/resultats-classe`, sur Dio direct : les réponses
/// gardent leurs en-têtes (`ETag`, `X-Document-Status`, `Retry-After`).
///
/// Un `304` est rendu comme une réponse, jamais levé : la copie fait foi.
class ClassResultsApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;
  final ResultatsEditionsApi _pdf;

  ClassResultsApi(this._dio, this._extras)
    : _pdf = ResultatsEditionsApi(_dio, _extras);

  Future<Response<Object?>> classResults(
    Map<String, dynamic> query, {
    String? etag,
  }) => _dio.get<Object?>(
    AppConstants.classResultsEndpoint,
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

  Future<Object?> sheet(String studentId, Map<String, dynamic> query) async {
    final response = await _dio.get<Object?>(
      _student(AppConstants.classResultsStudentEndpoint, studentId),
      queryParameters: query,
      options: Options(extra: _extras),
    );
    return response.data;
  }

  /// ⚠️ Chaque appel consomme un numéro de pièce CL : l'appelant garde les
  /// octets plutôt que de redemander.
  Future<PrintableDocument> rankingPdf(Map<String, dynamic> query) =>
      _pdf.pdfAt(AppConstants.classResultsPdfEndpoint, query, 'classement.pdf');

  Future<ClassResultsSpreadsheet> rankingXlsx(
    Map<String, dynamic> query,
  ) async {
    final response = await _dio.get<List<int>>(
      AppConstants.classResultsXlsxEndpoint,
      queryParameters: query,
      options: Options(
        extra: _extras,
        responseType: ResponseType.bytes,
        headers: {'Accept': AppConstants.xlsxAcceptHeader},
        receiveTimeout: AppConstants.recouvrementRelanceListTimeout,
      ),
    );
    final bytes = Uint8List.fromList(response.data ?? const []);
    ExportBytesGuard.check(
      bytes,
      response.headers.value(Headers.contentTypeHeader),
      RecoveryExportFormat.xlsx,
    );
    return ClassResultsSpreadsheet(
      bytes: bytes,
      fileName:
          ContentDispositionParser.fileName(
            response.headers.value('content-disposition'),
          ) ??
          'classement.xlsx',
    );
  }

  /// Le bulletin scellé s'il couvre la cible, sinon le provisoire (sans
  /// numéro). Le statut vient de `X-Document-Status`.
  Future<ClassResultsBulletin> bulletin(
    String studentId,
    Map<String, dynamic> query,
  ) async {
    final response = await _dio.get<List<int>>(
      _student(AppConstants.classResultsBulletinEndpoint, studentId),
      queryParameters: query,
      options: Options(
        extra: _extras,
        responseType: ResponseType.bytes,
        headers: {'Accept': AppConstants.pdfAcceptHeader},
        receiveTimeout: AppConstants.recouvrementRelanceListTimeout,
      ),
    );
    final bytes = Uint8List.fromList(response.data ?? const []);
    ExportBytesGuard.check(
      bytes,
      response.headers.value(Headers.contentTypeHeader),
      RecoveryExportFormat.pdf,
    );
    final sealed =
        response.headers.value('x-document-status')?.toUpperCase() == 'SEALED';
    return ClassResultsBulletin(
      sealed: sealed,
      document: PrintableDocument(
        bytes: bytes,
        fileName:
            ContentDispositionParser.fileName(
              response.headers.value('content-disposition'),
            ) ??
            'bulletin.pdf',
        reference: sealed ? response.headers.value('x-document-number') : null,
      ),
    );
  }

  /// ⚠️ Pièce FE numérotée : un appel = un numéro.
  Future<PrintableDocument> evolutionPdf(
    String studentId,
    Map<String, dynamic> query,
  ) => _pdf.pdfAt(
    _student(AppConstants.classResultsEvolutionEndpoint, studentId),
    query,
    'evolution.pdf',
  );

  static String _student(String path, String studentId) =>
      path.replaceFirst('{studentId}', Uri.encodeComponent(studentId));
}
