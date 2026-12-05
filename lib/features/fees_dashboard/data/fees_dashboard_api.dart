import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/recouvrement/data/export_bytes_guard.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

/// Les quatre routes de `/finance-stats/fees`, en Dio direct (patron du
/// Recouvrement v2) : aucune génération, et les exports gardent leurs
/// en-têtes.
class FeesDashboardApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const FeesDashboardApi(this._dio, this._extras);

  /// Un rendu PDF prend plusieurs secondes sur une grosse fenêtre : le délai
  /// de guichet le couperait, et l'appel suivant tomberait sur le 429 d'un
  /// rendu qu'on croirait abandonné.
  static const Duration _exportTimeout = Duration(seconds: 60);

  Future<Object?> dashboard(Map<String, dynamic> query) =>
      _json(AppConstants.feesDashboardEndpoint, query);

  Future<Object?> payments(Map<String, dynamic> query) =>
      _json(AppConstants.feesPaymentsEndpoint, query);

  Future<CashReportFile> export(
    Map<String, dynamic> query,
    CashReportFormat format,
  ) async {
    final pdf = format == CashReportFormat.pdf;
    final response = await _dio.get<List<int>>(
      pdf
          ? AppConstants.feesPaymentsPdfEndpoint
          : AppConstants.feesPaymentsXlsxEndpoint,
      queryParameters: query,
      options: Options(
        extra: _extras,
        responseType: ResponseType.bytes,
        headers: {
          'Accept': pdf
              ? AppConstants.pdfAcceptHeader
              : AppConstants.xlsxAcceptHeader,
        },
        receiveTimeout: _exportTimeout,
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
          'frais-percus.${format.name}',
    );
  }

  Future<Object?> _json(String path, Map<String, dynamic> query) async {
    final response = await _dio.get<Object?>(
      path,
      queryParameters: query,
      options: Options(extra: _extras),
    );
    return response.data;
  }
}
