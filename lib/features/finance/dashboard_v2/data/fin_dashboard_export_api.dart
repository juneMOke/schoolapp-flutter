import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/recouvrement/data/export_bytes_guard.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

/// Les exports du journal, en Dio direct : réponse binaire, en-têtes lus
/// (nom du fichier, numéro de la pièce), délai long d'un rendu PDF.
class FinDashboardExportApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const FinDashboardExportApi(this._dio, this._extras);

  Future<CashReportFile> export(
    Map<String, dynamic> query,
    CashReportFormat format,
  ) async {
    final pdf = format == CashReportFormat.pdf;
    final response = await _dio.get<List<int>>(
      pdf
          ? AppConstants.finDashPaymentsPdfEndpoint
          : AppConstants.finDashPaymentsXlsxEndpoint,
      queryParameters: query,
      options: Options(
        extra: _extras,
        responseType: ResponseType.bytes,
        headers: {
          'Accept': pdf
              ? AppConstants.pdfAcceptHeader
              : AppConstants.xlsxAcceptHeader,
        },
        receiveTimeout: AppConstants.finDashExportTimeout,
      ),
    );
    final bytes = Uint8List.fromList(response.data ?? const []);
    ExportBytesGuard.check(
      bytes,
      response.headers.value(Headers.contentTypeHeader),
      pdf ? RecoveryExportFormat.pdf : RecoveryExportFormat.xlsx,
    );
    return CashReportFile(
      bytes: bytes,
      format: format,
      fileName:
          ContentDispositionParser.fileName(
            response.headers.value('content-disposition'),
          ) ??
          'journal-de-caisse.${format.name}',
    );
  }
}
