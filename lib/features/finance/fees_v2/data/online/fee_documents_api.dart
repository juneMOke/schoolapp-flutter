import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/recouvrement/data/export_bytes_guard.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';

/// Les pièces BC et BG (contrat §1.3) : composées par le serveur,
/// numérotées, non archivées. Dio direct : les en-têtes comptent
/// (`X-Document-Number`, `Content-Disposition`).
class FeeDocumentsApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const FeeDocumentsApi(this._dio, this._extras);

  Future<PrintableDocument> classSheet({
    required String academicYearId,
    required String levelId,
  }) => _pdf(AppConstants.feeItemsClassSheetEndpoint, {
    'academicYearId': academicYearId,
    'schoolLevelId': levelId,
  }, 'bareme-classe.pdf');

  Future<PrintableDocument> schoolGrid(String academicYearId) => _pdf(
    AppConstants.feeItemsGridPdfEndpoint,
    {'academicYearId': academicYearId},
    'grille-tarifaire.pdf',
  );

  Future<PrintableDocument> _pdf(
    String path,
    Map<String, dynamic> query,
    String fallbackName,
  ) async {
    final response = await _dio.get<List<int>>(
      path,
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
    final number = response.headers.value('x-document-number')?.trim();
    return PrintableDocument(
      bytes: bytes,
      fileName:
          ContentDispositionParser.fileName(
            response.headers.value('content-disposition'),
          ) ??
          fallbackName,
      reference: number == null || number.isEmpty ? null : number,
    );
  }
}
