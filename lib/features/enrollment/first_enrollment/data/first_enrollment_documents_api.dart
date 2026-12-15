import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/recouvrement/data/export_bytes_guard.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';

/// Les documents de la liste Première inscription, composés par le serveur
/// (contrat §3-§4). Dio direct : les en-têtes comptent (`X-Document-Number`).
///
/// ⚠️ Chaque PDF de liste consomme un numéro de pièce LN : l'appelant garde
/// les octets plutôt que de redemander.
class FirstEnrollmentDocumentsApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const FirstEnrollmentDocumentsApi(this._dio, this._extras);

  /// La liste entière sur les critères de l'écran.
  Future<PrintableDocument> list(
    Map<String, dynamic> query, {
    required bool pdf,
  }) => _read(
    _dio.get<List<int>>(
      pdf
          ? AppConstants.firstEnrollmentPdfEndpoint
          : AppConstants.firstEnrollmentXlsxEndpoint,
      queryParameters: query,
      options: _options(pdf: pdf),
    ),
    pdf: pdf,
    fallbackName: 'premiere-inscription.${pdf ? 'pdf' : 'xlsx'}',
  );

  /// L'Excel des élèves cochés (avenant 2 : 500 ids ne tiennent pas dans une
  /// adresse).
  Future<PrintableDocument> selectionXlsx(List<String> ids, String sort) =>
      _read(
        _dio.post<List<int>>(
          AppConstants.firstEnrollmentSelectionXlsxEndpoint,
          data: {'enrollmentIds': ids, 'sort': sort},
          options: _options(pdf: false),
        ),
        pdf: false,
        fallbackName: 'premiere-inscription-selection.xlsx',
      );

  /// Les fiches d'inscription des élèves cochés, l'une après l'autre, dans
  /// l'ordre envoyé. Rappeler la route ne consomme aucun numéro (§4).
  Future<PrintableDocument> sheets(List<String> ids) => _read(
    _dio.post<List<int>>(
      AppConstants.enrollmentSheetsEndpoint,
      data: {'enrollmentIds': ids},
      options: _options(
        pdf: true,
        timeout: AppConstants.enrollmentSheetsTimeout,
      ),
    ),
    pdf: true,
    fallbackName: 'fiches-inscription.pdf',
  );

  Options _options({
    required bool pdf,
    Duration timeout = AppConstants.recouvrementRelanceListTimeout,
  }) => Options(
    extra: _extras,
    responseType: ResponseType.bytes,
    headers: {
      'Accept': pdf
          ? AppConstants.pdfAcceptHeader
          : AppConstants.xlsxAcceptHeader,
    },
    // Le serveur compose en mémoire avant de répondre.
    receiveTimeout: timeout,
  );

  static Future<PrintableDocument> _read(
    Future<Response<List<int>>> call, {
    required bool pdf,
    required String fallbackName,
  }) async {
    final response = await call;
    final bytes = Uint8List.fromList(response.data ?? const []);
    ExportBytesGuard.check(
      bytes,
      response.headers.value(Headers.contentTypeHeader),
      pdf ? RecoveryExportFormat.pdf : RecoveryExportFormat.xlsx,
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
