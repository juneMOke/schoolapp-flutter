import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/outbox_author.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';

/// Les échanges binaires des pièces jointes d'un élève (R10) : verser
/// (multipart), retirer, relire les octets.
///
/// Écrits sur Dio, comme les pièces du dossier agent qu'ils calquent : la
/// partie `metadata` part en `application/json`. Les champs `id` et `kind`
/// sont aussi posés à plat, comme le décrit le contrat.
class StudentDocumentApi {
  final Dio _dio;

  const StudentDocumentApi(this._dio);

  static String _path(String template, Map<String, String> ids) {
    var path = template;
    ids.forEach(
      (key, value) =>
          path = path.replaceFirst('{$key}', Uri.encodeComponent(value)),
    );
    return path;
  }

  /// Rend `true` si le serveur dit la pièce déjà RETIRÉE (`removedAt`) :
  /// un rejeu après retrait ne la ressuscite jamais (contrat B6).
  Future<bool> upload(
    Map<String, dynamic> extras,
    StudentDocumentUpload upload,
    Uint8List bytes,
  ) async {
    final metadata = {
      'id': upload.id,
      'kind': upload.kind.wire,
      // Bulletin : sa classe (obligatoire, v2) ; interdite ailleurs.
      if (upload.level != null) 'schoolLevelId': upload.level!.schoolLevelId,
      'fileName': upload.fileName,
      'mimeType': upload.mimeType,
      'sizeBytes': upload.sizeBytes,
      'sha256': upload.sha256,
      'capturedAt': upload.capturedAt,
      if (upload.authorId != null) kOutboxAuthorIdKey: upload.authorId,
    };
    final form = FormData.fromMap({
      'id': upload.id,
      'kind': upload.kind.wire,
      'metadata': MultipartFile.fromString(
        jsonEncode(metadata),
        contentType: DioMediaType('application', 'json'),
      ),
      'file': MultipartFile.fromBytes(
        bytes,
        filename: upload.fileName ?? upload.id,
        contentType: DioMediaType.parse(upload.mimeType),
      ),
    });
    final response = await _dio.post<Object?>(
      _path(AppConstants.syncStudentDocumentsEndpoint, {
        'studentId': upload.studentId,
      }),
      data: form,
      options: Options(extra: extras),
    );
    final body = response.data;
    final document = body is Map ? body['document'] : null;
    return document is Map && document['removedAt'] != null;
  }

  Future<void> delete(
    Map<String, dynamic> extras, {
    required String studentId,
    required String documentId,
  }) => _dio.delete<Object?>(
    _path(AppConstants.syncStudentDocumentEndpoint, {
      'studentId': studentId,
      'documentId': documentId,
    }),
    options: Options(extra: extras),
  );

  Future<Uint8List> download(
    Map<String, dynamic> extras, {
    required String studentId,
    required String documentId,
  }) async {
    final response = await _dio.get<List<int>>(
      _path(AppConstants.studentDocumentContentEndpoint, {
        'studentId': studentId,
        'documentId': documentId,
      }),
      options: Options(extra: extras, responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data ?? const []);
  }
}
