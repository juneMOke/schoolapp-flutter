import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/recouvrement/data/export_bytes_guard.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

/// Les routes du tableau de bord v2 des inscriptions (contrat
/// `INSCRIPTIONS_TDB_V2_CONTRAT_BACK.md`), toutes calculées par le serveur.
/// La liste nominative reste dans `EnrollmentDirectoryApi`, qu'elle partage
/// avec la v1 jusqu'au retrait de l'ancien écran.
class EnrollmentDashboardApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const EnrollmentDashboardApi(this._dio, this._extras);

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, dynamic>? query,
  ]) async {
    final response = await _dio.get<Object?>(
      path,
      queryParameters: query,
      options: Options(extra: _extras),
    );
    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw FormatException('Réponse illisible : $path');
    }
    return body;
  }

  /// §2 — l'année entière, sans paramètre.
  Future<Map<String, dynamic>> overview() =>
      _get(AppConstants.enrollmentOverviewEndpoint);

  /// §3 — la seule ressource soumise à une période.
  Future<Map<String, dynamic>> rhythm(Map<String, String> period) =>
      _get(AppConstants.enrollmentRhythmEndpoint, period);

  /// §5 — 404 en mode case à cocher ou sans année précédente.
  Future<Map<String, dynamic>> reenrollment() =>
      _get(AppConstants.enrollmentReenrollmentEndpoint);

  /// §5 — « À relancer », par 10.
  Future<Map<String, dynamic>> pendingReenrollment(
    Map<String, dynamic> query,
  ) => _get(AppConstants.enrollmentReenrollmentPendingEndpoint, query);

  /// §7 — le tableau « Effectif par classe » entier : PDF (pièce EC) ou
  /// classeur.
  Future<CashReportFile> classesExport(CashReportFormat format) async {
    final pdf = format == CashReportFormat.pdf;
    final response = await _dio.get<List<int>>(
      pdf
          ? AppConstants.enrollmentClassesPdfEndpoint
          : AppConstants.enrollmentClassesXlsxEndpoint,
      options: Options(
        extra: _extras,
        responseType: ResponseType.bytes,
        headers: {
          'Accept': pdf
              ? AppConstants.pdfAcceptHeader
              : AppConstants.xlsxAcceptHeader,
        },
        receiveTimeout: AppConstants.recouvrementRelanceListTimeout,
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
      fileName:
          ContentDispositionParser.fileName(
            response.headers.value('content-disposition'),
          ) ??
          'effectif-par-classe.${pdf ? 'pdf' : 'xlsx'}',
      format: format,
    );
  }
}
