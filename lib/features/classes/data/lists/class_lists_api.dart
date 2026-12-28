import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_dto.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';
import 'package:school_app_flutter/features/documents/data/utils/content_disposition_parser.dart';
import 'package:school_app_flutter/features/recouvrement/data/export_bytes_guard.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';

/// Les documents des listes d'élèves et le titulaire d'une classe.
class ClassListsApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const ClassListsApi(this._dio, this._extras);

  Future<PrintableDocument> download(
    ClassListRequest request, {
    CancelToken? cancel,
  }) async {
    final pdf = request.options.format == ClassListFormat.pdf;
    final response = await _dio.post<List<int>>(
      pdf
          ? AppConstants.classListsPdfEndpoint
          : AppConstants.classListsXlsxEndpoint,
      data: request.toJson(),
      cancelToken: cancel,
      options: Options(
        extra: _extras,
        responseType: ResponseType.bytes,
        headers: {
          'Accept': pdf
              ? AppConstants.pdfAcceptHeader
              : AppConstants.xlsxAcceptHeader,
        },
        // Toute l'école se compose en mémoire avant la première réponse.
        receiveTimeout: AppConstants.enrollmentSheetsTimeout,
      ),
    );
    final bytes = Uint8List.fromList(response.data ?? const []);
    ExportBytesGuard.check(
      bytes,
      response.headers.value(Headers.contentTypeHeader),
      pdf ? RecoveryExportFormat.pdf : RecoveryExportFormat.xlsx,
    );
    return PrintableDocument(
      bytes: bytes,
      fileName:
          ContentDispositionParser.fileName(
            response.headers.value('content-disposition'),
          ) ??
          'liste-eleves.${pdf ? 'pdf' : 'xlsx'}',
    );
  }

  Future<List<HomeroomCandidate>> teachers() async {
    final response = await _dio.get<Object?>(
      AppConstants.teachersEndpoint,
      options: Options(extra: _extras),
    );
    final body = response.data;
    return [
      if (body is List)
        for (final item in body)
          // Un enseignant parti ne se propose plus ; sans précision, il est là.
          if (item is Map && item['id'] is String && item['active'] != false)
            HomeroomCandidate(
              id: item['id'] as String,
              lastName: _text(item['lastName']),
              surname: _text(item['middleName']),
              firstName: _text(item['firstName']),
            ),
    ];
  }

  /// La classe telle que le serveur l'a enregistrée ; nul si sa réponse ne la
  /// décrit pas.
  Future<ClassroomDto?> setHomeroomTeacher(
    String classroomId,
    String? teacherId,
  ) async {
    final response = await _dio.put<Object?>(
      AppConstants.homeroomTeacherEndpoint(classroomId),
      data: {'teacherId': teacherId},
      options: Options(extra: _extras),
    );
    final body = response.data;
    if (body is! Map<String, dynamic> || body['id'] != classroomId) return null;
    try {
      return ClassroomDto.fromJson(body);
    } catch (_) {
      // Enregistré, mais décrit à moitié : ce n'est pas un échec.
      return null;
    }
  }

  static String _text(Object? raw) => raw is String ? raw.trim() : '';
}
