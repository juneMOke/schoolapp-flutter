import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/outbox_author.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_document_dto.dart';

/// Les échanges de la pièce jointe d'une justification. Sur Dio et non sur
/// Retrofit : la partie `metadata` part en `application/json`, ce que le
/// générateur ne sait pas dire d'une partie.
class StaffAttendanceDocumentApi {
  final Dio _dio;

  const StaffAttendanceDocumentApi(this._dio);

  Future<StaffAttendanceDocumentDto> upload(
    Map<String, dynamic> extras,
    StaffAttendanceDocumentGestureDto request,
    Uint8List bytes, {
    required String mimeType,
    String? fileName,
  }) async {
    final response = await _dio.post<Object?>(
      AppConstants.syncStaffAttendanceDocumentsOfRecordEndpoint.replaceFirst(
        '{attendanceId}',
        Uri.encodeComponent(request.attendanceId),
      ),
      data: FormData.fromMap({
        'metadata': MultipartFile.fromString(
          jsonEncode(request.toMetadata()),
          contentType: DioMediaType('application', 'json'),
        ),
        'file': MultipartFile.fromBytes(
          bytes,
          filename: fileName ?? request.id,
          contentType: DioMediaType.parse(mimeType),
        ),
      }),
      options: Options(extra: extras),
    );
    return StaffAttendanceDocumentDto.parseAck(response.data);
  }

  Future<void> remove(
    Map<String, dynamic> extras,
    StaffAttendanceDocumentGestureDto request,
  ) => _dio.delete<Object?>(
    AppConstants.syncStaffAttendanceDocumentEndpoint
        .replaceFirst(
          '{attendanceId}',
          Uri.encodeComponent(request.attendanceId),
        )
        .replaceFirst('{documentId}', Uri.encodeComponent(request.id)),
    queryParameters: {kOutboxAuthorIdKey: request.authorId},
    options: Options(extra: extras),
  );

  Future<StaffAttendanceDocumentPageDto> pull(
    Map<String, dynamic> extras,
    String? cursor,
    int limit,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      AppConstants.syncStaffAttendanceDocumentsEndpoint,
      queryParameters: {'cursor': ?cursor, 'limit': limit},
      options: Options(extra: extras),
    );
    return StaffAttendanceDocumentPageDto.fromJson(response.data!);
  }

  Future<Uint8List> download(
    Map<String, dynamic> extras,
    String documentId,
  ) async {
    final response = await _dio.get<List<int>>(
      AppConstants.staffAttendanceDocumentContentEndpoint.replaceFirst(
        '{documentId}',
        Uri.encodeComponent(documentId),
      ),
      options: Options(extra: extras, responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data ?? const []);
  }
}
