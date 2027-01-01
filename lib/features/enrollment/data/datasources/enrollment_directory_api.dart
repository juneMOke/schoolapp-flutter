import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/recouvrement/data/export_bytes_guard.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

/// Liste nominative du tableau de bord des inscriptions et ses exports,
/// calculés par le serveur (règle 14 : une seule source, PDF composé par le
/// serveur) — contrat Inscriptions v1, B4.
class EnrollmentDirectoryApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const EnrollmentDirectoryApi(this._dio, this._extras);

  Future<StudentDirectoryPage> students(StudentDirectoryQuery query) async {
    final response = await _dio.get<Object?>(
      AppConstants.enrollmentDirectoryEndpoint,
      queryParameters: query.toQuery(),
      options: Options(extra: _extras),
    );
    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Liste nominative illisible');
    }
    return pageFromJson(body);
  }

  /// Le PDF (pièce LN numérotée) ou le classeur de la liste filtrée.
  Future<CashReportFile> export(
    StudentDirectoryQuery query,
    CashReportFormat format,
  ) async {
    final pdf = format == CashReportFormat.pdf;
    final response = await _dio.get<List<int>>(
      pdf
          ? AppConstants.enrollmentDirectoryPdfEndpoint
          : AppConstants.enrollmentDirectoryXlsxEndpoint,
      queryParameters: query.toQuery(paged: false),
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
          'liste-nominative.${pdf ? 'pdf' : 'xlsx'}',
      format: format,
    );
  }

  /// Classeur des élèves de l'an dernier en attente de réinscription (R31) ;
  /// avec [query], le statut et la classe de la liste à l'écran (sans page).
  Future<CashReportFile> pendingReenrollmentXlsx([
    PendingReenrollmentQuery? query,
  ]) async {
    final response = await _dio.get<List<int>>(
      AppConstants.enrollmentReenrollmentPendingXlsxEndpoint,
      queryParameters: query == null
          ? null
          : ({...query.toQuery()}
              ..remove('page')
              ..remove('size')),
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
    return CashReportFile(
      bytes: bytes,
      fileName:
          ContentDispositionParser.fileName(
            response.headers.value('content-disposition'),
          ) ??
          'reinscription-en-attente.xlsx',
      format: CashReportFormat.xlsx,
    );
  }

  /// Fixe (ou efface, `null` = rentrée + 14 jours) la date du passage en
  /// « Non réinscrit » de l'année [academicYearId] (R25, Q4).
  Future<void> setReenrollmentDeadline(
    String academicYearId,
    String? deadline,
  ) => _dio.put<Object?>(
    AppConstants.academicYearReenrollmentDeadlineEndpoint(academicYearId),
    data: {'reenrollmentDeadline': deadline},
    options: Options(extra: _extras),
  );

  static int _int(Object? v) => (v as num?)?.toInt() ?? 0;

  static StudentDirectoryPage pageFromJson(Map<String, dynamic> j) {
    final columns = (j['columns'] as List<dynamic>? ?? const []).cast<String>();
    final counts = j['counts'] as Map<String, dynamic>? ?? const {};
    return StudentDirectoryPage(
      rows: [
        for (final raw in (j['content'] as List<dynamic>? ?? const []))
          if (raw is Map<String, dynamic>) rowFromJson(raw),
      ],
      counts: StudentDirectoryCounts(
        total: _int(counts['total']),
        incomplete: _int(counts['incomplete']),
        deactivated: _int(counts['deactivated']),
        noGuardian: _int(counts['noGuardian']),
        withoutGuardian: _int(counts['withoutGuardian']),
        withArrears: (counts['withArrears'] as num?)?.toInt(),
      ),
      page: _int(j['page']),
      totalPages: _int(j['totalPages']),
      totalElements: _int(j['totalElements']),
      arrearsServed: columns.contains('ARREARS'),
      academicYearName: j['academicYearName'] as String?,
    );
  }

  static StudentDirectoryRow rowFromJson(Map<String, dynamic> j) {
    final guardian = j['guardian'] as Map<String, dynamic>?;
    final dossier = j['dossier'] as Map<String, dynamic>? ?? const {};
    final arrears = j['arrears'];
    return StudentDirectoryRow(
      studentId: j['studentId'] as String,
      enrollmentId: j['enrollmentId'] as String?,
      lastName: j['lastName'] as String? ?? '',
      surname: j['surname'] as String?,
      firstName: j['firstName'] as String?,
      gender: j['gender'] as String?,
      classroomName: j['classroomName'] as String?,
      cycleLabel: j['cycleLabel'] as String?,
      levelLabel: j['levelLabel'] as String?,
      type: switch (j['type']) {
        'NEW' => DirectoryType.newStudent,
        'FORMER' => DirectoryType.formerStudent,
        _ => null,
      },
      enrollmentDate: j['enrollmentDate'] as String?,
      guardianName: guardian == null
          ? null
          : [
              guardian['lastName'],
              guardian['surname'],
              guardian['firstName'],
            ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' '),
      guardianPhone: guardian?['phone'] as String?,
      missing: [
        for (final code in (dossier['missing'] as List<dynamic>? ?? const []))
          ?DossierGap.fromWire(code as String?),
      ],
      deactivated: (dossier['deactivated'] as bool?) ?? false,
      arrears: arrears is List
          ? MoneyBag.of([
              for (final m in arrears)
                if (m is Map<String, dynamic>)
                  Money.parse(
                    _int(m['amountInCents']),
                    (m['currency'] as String?) ?? '',
                  ),
            ])
          : null,
    );
  }
}
